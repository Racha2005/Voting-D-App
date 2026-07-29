// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract Voting {

    struct Candidate {
        uint id;
        string name;
        string party;
        uint voteCount;
    }

    mapping(uint => Candidate) public candidates;
    mapping(address => mapping(uint => bool)) public hasVotedForPosition;
    uint public candidateCount;
    address public owner;
    bool public votingOpen;

    event VoteCast(address indexed voter, uint indexed candidateId);
    event CandidateAdded(uint indexed id, string name, string party);

    constructor() {
        owner = msg.sender;
        votingOpen = true;
        addCandidateInternal("Candidate 1", "School Captain");
        addCandidateInternal("Candidate 2", "School Captain");
        addCandidateInternal("Candidate 3", "School Captain");
        addCandidateInternal("Candidate 1", "Sports Captain");
        addCandidateInternal("Candidate 2", "Sports Captain");
        addCandidateInternal("Candidate 3", "Sports Captain");
        addCandidateInternal("Candidate 1", "Vice Captain");
        addCandidateInternal("Candidate 2", "Vice Captain");
        addCandidateInternal("Candidate 3", "Vice Captain");
    }

    function addCandidateInternal(string memory _name, string memory _party) private {
        candidateCount++;
        candidates[candidateCount] = Candidate(candidateCount, _name, _party, 0);
    }

    function addCandidate(string memory _name, string memory _party) public {
        require(msg.sender == owner, "Only owner can add candidates");
        candidateCount++;
        candidates[candidateCount] = Candidate(candidateCount, _name, _party, 0);
        emit CandidateAdded(candidateCount, _name, _party);
    }

    function getPositionId(string memory _party) public pure returns (uint) {
        if (keccak256(bytes(_party)) == keccak256(bytes("School Captain"))) return 1;
        if (keccak256(bytes(_party)) == keccak256(bytes("Sports Captain"))) return 2;
        return 3;
    }

    function vote(uint _candidateId) public {
        require(votingOpen, "Voting is closed");
        require(_candidateId > 0 && _candidateId <= candidateCount, "Invalid candidate");
        string memory party = candidates[_candidateId].party;
        uint positionId = getPositionId(party);
        require(!hasVotedForPosition[msg.sender][positionId], "Already voted for this position");
        hasVotedForPosition[msg.sender][positionId] = true;
        candidates[_candidateId].voteCount++;
        emit VoteCast(msg.sender, _candidateId);
    }

    function hasVoted(address _voter) public view returns (bool) {
        return hasVotedForPosition[_voter][1] &&
               hasVotedForPosition[_voter][2] &&
               hasVotedForPosition[_voter][3];
    }

    function getCandidate(uint _id) public view returns (
        uint, string memory, string memory, uint
    ) {
        Candidate memory c = candidates[_id];
        return (c.id, c.name, c.party, c.voteCount);
    }

    function closeVoting() public {
        require(msg.sender == owner, "Only owner can close voting");
        votingOpen = false;
    }
}