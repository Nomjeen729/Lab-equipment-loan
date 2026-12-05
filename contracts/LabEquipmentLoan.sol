// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract LabEquipmentLoan {
    enum Status { Requested, Approved, Borrowed, Returned, Cancelled }

    struct Equipment {
        string name;
        uint256 activeLoanId;
    }

    struct Loan {
        uint256 equipmentId;
        address borrower;
        Status status;
    }

    address public immutable manager;
    uint256 public equipmentCount;
    uint256 public loanCount;

    mapping(uint256 => Equipment) private equipment;
    mapping(uint256 => Loan) private loans;

    event EquipmentAdded(uint256 indexed equipmentId, string name);
    event LoanRequested(
        uint256 indexed loanId,
        uint256 indexed equipmentId,
        address indexed borrower
    );
    event LoanStatusChanged(uint256 indexed loanId, Status status);

    constructor() {
        manager = msg.sender;
    }

    modifier onlyManager() {
        require(msg.sender == manager, "Manager only");
        _;
    }

    function addEquipment(string calldata name)
        external onlyManager returns (uint256 equipmentId)
    {
        require(bytes(name).length > 0, "Name required");
        equipmentId = ++equipmentCount;
        equipment[equipmentId] = Equipment(name, 0);
        emit EquipmentAdded(equipmentId, name);
    }

    function requestLoan(uint256 equipmentId)
        external returns (uint256 loanId)
    {
        checkEquipmentId(equipmentId);
        loanId = ++loanCount;
        loans[loanId] = Loan(equipmentId, msg.sender, Status.Requested);
        emit LoanRequested(loanId, equipmentId, msg.sender);
    }

    function approveLoan(uint256 loanId) external onlyManager {
        checkLoanId(loanId);
        Loan storage loan = loans[loanId];
        require(loan.status == Status.Requested, "Loan must be requested");

        Equipment storage item = equipment[loan.equipmentId];
        require(item.activeLoanId == 0, "Equipment unavailable");

        // Reserve the equipment as soon as the request is approved.
        item.activeLoanId = loanId;
        loan.status = Status.Approved;
        emit LoanStatusChanged(loanId, loan.status);
    }

    function handOver(uint256 loanId) external onlyManager {
        checkLoanId(loanId);
        Loan storage loan = loans[loanId];
        require(loan.status == Status.Approved, "Loan must be approved");

        loan.status = Status.Borrowed;
        emit LoanStatusChanged(loanId, loan.status);
    }

    function confirmReturn(uint256 loanId) external onlyManager {
        checkLoanId(loanId);
        Loan storage loan = loans[loanId];
        require(loan.status == Status.Borrowed, "Loan must be borrowed");

        // Release the equipment and keep the loan record for auditing.
        loan.status = Status.Returned;
        equipment[loan.equipmentId].activeLoanId = 0;
        emit LoanStatusChanged(loanId, loan.status);
    }

    function cancelRequest(uint256 loanId) external {
        checkLoanId(loanId);
        Loan storage loan = loans[loanId];
        require(msg.sender == loan.borrower, "Borrower only");
        require(loan.status == Status.Requested, "Loan must be requested");

        loan.status = Status.Cancelled;
        emit LoanStatusChanged(loanId, loan.status);
    }

    function getEquipment(uint256 equipmentId)
        external view returns (string memory name, uint256 activeLoanId)
    {
        checkEquipmentId(equipmentId);
        Equipment storage item = equipment[equipmentId];
        return (item.name, item.activeLoanId);
    }

    function getLoan(uint256 loanId)
        external view returns (
            uint256 equipmentId,
            address borrower,
            Status status
        )
    {
        checkLoanId(loanId);
        Loan storage loan = loans[loanId];
        return (loan.equipmentId, loan.borrower, loan.status);
    }

    function checkEquipmentId(uint256 equipmentId) private view {
        require(
            equipmentId > 0 && equipmentId <= equipmentCount,
            "Equipment not found"
        );
    }

    function checkLoanId(uint256 loanId) private view {
        require(loanId > 0 && loanId <= loanCount, "Loan not found");
    }
}
