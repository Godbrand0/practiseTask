// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

contract DAO {
    struct PROPOSALS{
        string content;
        address user;
        bool pending;
        bool passed;
        bool failed;
        uint UID;
        uint numberOfApprovals;
        uint numberOfDisapprovals;
    }
    struct PASSED_PROPSALS{
        string content;
        bool passed;
        uint UID;
        address user;
    }
    PASSED_PROPSALS[] passed_proposals;
    address[3] admins;

    struct FAILED{
        string content;
        bool failed;
        uint UID;
        address user;
    }
    FAILED[] failed_proposals;

    struct USER{
        string name;
        address userAddress;
       
    }
    PROPOSALS[] proposed;

    USER[] users;

    uint constant MINIMUN = 3;

    mapping (address => bool) private ISADMIN;
    mapping (address => PROPOSALS) private proposals;
    mapping (uint => PROPOSALS) private proposalID;

    constructor(address[3] memory _admin) {
        require(_admin.length == 3, "complete admins");
       for (uint i=0; i<_admin.length; i++) 
       {
        ISADMIN[_admin[1]] = true;
       }
       admins = _admin;
    }
    modifier onlyAdmin(){
       require(ISADMIN[msg.sender], "not admin");
       _;
    }
    uint private nextID;

    function joinDao(string memory _name) external {
        USER memory newUser;
        newUser.name = _name;
        newUser.userAddress = msg.sender;
        users.push(newUser);
    }
    function createProposal(string memory _content) external {
        
        PROPOSALS memory newProposals;
        newProposals.content= _content;
        newProposals.user = msg.sender;
        newProposals.pending=true;
        newProposals.failed=false;
        newProposals.passed=false;
        newProposals.UID =nextID++;
        newProposals.numberOfApprovals=0;
        newProposals.numberOfDisapprovals=0;
        proposed.push(newProposals);
    }
    function approveProposal(uint _UID) external onlyAdmin()returns (PROPOSALS memory) {
        
        
        PROPOSALS storage proposal = proposed[_UID];
        PASSED_PROPSALS memory PASSED;
        if (proposal.numberOfApprovals<2) {
            proposal.numberOfApprovals +=1;
            proposal.pending = true;
            proposal.passed = false;
            
        }else if (proposal.numberOfApprovals>2) {
            proposal.pending = false;
            PASSED.content= proposal.content;
            PASSED.passed = true;
            PASSED.user = proposal.user;
            passed_proposals.push(PASSED);
        }

    }

    function rejectProposal(uint _UID) external onlyAdmin() returns (   PROPOSALS memory)  {
   
        PROPOSALS storage proposal = proposed[_UID];
        FAILED memory FAILS;
        if (proposal.numberOfDisapprovals<2) {
            proposal.numberOfDisapprovals +=1;
            proposal.pending = true;
            proposal.passed = false;
            
        }else if (proposal.numberOfDisapprovals>2) {
            proposal.pending = false;
            FAILS.content= proposal.content;
            FAILS.failed = true;
            FAILS.user = proposal.user;
            failed_proposals.push(FAILS);
        }
    }
}