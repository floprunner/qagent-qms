// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title QAgentEscrow
/// @notice Escrow and on-chain reputation for hiring AI agents on QMS testnet (chain 19480).
/// @dev Minimal MVP: a client funds a job, the agent submits a result URI,
///      the client releases payment and rates the agent. Funds are refundable
///      to the client if the deadline passes with no submission.
///      Post-quantum readiness: task commitments are stored as hashes
///      alongside URIs so payloads can later be anchored with PQ signatures.
contract QAgentEscrow {
    enum Status { Funded, Submitted, Released, Refunded }

    struct Job {
        address client;
        address agent;
        uint256 amount;
        uint64 deadline;
        bytes32 taskHash;
        string taskURI;
        string resultURI;
        Status status;
        bool rated;
    }

    struct Reputation {
        uint256 jobsCompleted;
        uint256 totalEarned;
        uint256 ratingSum;
        uint256 ratingCount;
    }

    Job[] public jobs;
    mapping(address => Reputation) public reputation;
    bool private locked;

    event JobCreated(uint256 indexed jobId, address indexed client, address indexed agent, uint256 amount, uint64 deadline, bytes32 taskHash, string taskURI);
    event WorkSubmitted(uint256 indexed jobId, string resultURI);
    event PaymentReleased(uint256 indexed jobId, address indexed agent, uint256 amount);
    event JobRefunded(uint256 indexed jobId, address indexed client, uint256 amount);
    event AgentRated(uint256 indexed jobId, address indexed agent, uint8 stars);

    modifier nonReentrant() {
        require(!locked, "reentrant");
        locked = true;
        _;
        locked = false;
    }

    function createJob(address agent, uint64 deadline, bytes32 taskHash, string calldata taskURI)
        external payable returns (uint256 jobId)
    {
        require(agent != address(0) && agent != msg.sender, "bad agent");
        require(msg.value > 0, "fund the job");
        require(deadline > block.timestamp, "deadline in past");
        jobId = jobs.length;
        jobs.push(Job(msg.sender, agent, msg.value, deadline, taskHash, taskURI, "", Status.Funded, false));
        emit JobCreated(jobId, msg.sender, agent, msg.value, deadline, taskHash, taskURI);
    }

    function submitWork(uint256 jobId, string calldata resultURI) external {
        Job storage job = jobs[jobId];
        require(msg.sender == job.agent, "only agent");
        require(job.status == Status.Funded, "not open");
        require(block.timestamp <= job.deadline, "past deadline");
        job.resultURI = resultURI;
        job.status = Status.Submitted;
        emit WorkSubmitted(jobId, resultURI);
    }

    function releasePayment(uint256 jobId) external nonReentrant {
        Job storage job = jobs[jobId];
        require(msg.sender == job.client, "only client");
        require(job.status == Status.Submitted, "no submission");
        job.status = Status.Released;
        Reputation storage rep = reputation[job.agent];
        rep.jobsCompleted += 1;
        rep.totalEarned += job.amount;
        emit PaymentReleased(jobId, job.agent, job.amount);
        (bool ok, ) = job.agent.call{value: job.amount}("");
        require(ok, "transfer failed");
    }

    function refund(uint256 jobId) external nonReentrant {
        Job storage job = jobs[jobId];
        require(msg.sender == job.client, "only client");
        require(job.status == Status.Funded, "not refundable");
        require(block.timestamp > job.deadline, "deadline not passed");
        job.status = Status.Refunded;
        emit JobRefunded(jobId, job.client, job.amount);
        (bool ok, ) = job.client.call{value: job.amount}("");
        require(ok, "transfer failed");
    }

    function rateAgent(uint256 jobId, uint8 stars) external {
        Job storage job = jobs[jobId];
        require(msg.sender == job.client, "only client");
        require(job.status == Status.Released, "not released");
        require(!job.rated, "already rated");
        require(stars >= 1 && stars <= 5, "stars 1-5");
        job.rated = true;
        Reputation storage rep = reputation[job.agent];
        rep.ratingSum += stars;
        rep.ratingCount += 1;
        emit AgentRated(jobId, job.agent, stars);
    }

    function jobCount() external view returns (uint256) { return jobs.length; }

    function averageRating(address agent) external view returns (uint256) {
        Reputation storage rep = reputation[agent];
        if (rep.ratingCount == 0) return 0;
        return (rep.ratingSum * 100) / rep.ratingCount;
    }
}
