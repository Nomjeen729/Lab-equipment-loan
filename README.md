# Lab Equipment Loans

A web app for managing laboratory equipment loans.

## Live Demo

[Open Lab Equipment Loans](https://nomjeen729.github.io/Lab-equipment-loan/)

## Project Structure

| File | Purpose |
| --- | --- |
| `index.html` | Web app interface |
| `README.md` | Project overview and demo link |
| [Smart contract](contracts/LabEquipmentLoan.sol) | Solidity source code |
| [`livedemo/`](livedemo/) | Screenshots of the live Lab Equipment Loans app |
| [`remixid/`](remixid/) | Screenshots of the smart contract in Remix IDE |

**Network:** Sepolia  
**Contract:** [View on Sepolia Etherscan](https://sepolia.etherscan.io/address/0xf2b8612c0d9c1AA0B070E128b00BF021a9FfebAf)

## How to Try It

1. Open the [live demo](https://nomjeen729.github.io/Lab-equipment-loan/), connect MetaMask, and switch to Sepolia.
2. With the manager wallet, add a piece of equipment. With a borrower wallet, request a loan for that equipment.
3. Switch back to the manager wallet and approve the request. The equipment is reserved as soon as the loan is approved.
4. Record the handover and check that the loan status changes to `Borrowed`.
5. Confirm the return and check that the loan status changes to `Returned`. The equipment is now available for another loan.

## Roles and Contract Guarantees

- The wallet that deploys the contract becomes the manager. Only the manager can add equipment, approve requests, record handovers, and confirm returns.
- A borrower can request a loan and cancel their own request while it is in the `Requested` state. An approved request cannot be cancelled.
- Each piece of equipment can have only one active loan at a time. Multiple requests can be submitted, but a second request cannot be approved while the equipment is reserved.
- The normal loan flow is `Requested → Approved → Borrowed → Returned`. The contract rejects attempts to skip a step.

## Manual Testing

| Test | Expected result | Actual result |
| --- | --- | --- |
| Complete a loan from request through return | Status is `Returned` and `getEquipment` shows `activeLoanId = 0`. | Pending |
| Call `handOver` as manager before approval | The call reverts with `Loan must be approved`. | Pending |
| Approve a second request while the same equipment is reserved | The call reverts with `Equipment unavailable`. | Pending |
| Call `approveLoan` from a wallet without manager access | The call reverts with `Manager only`. | Pending |

Screenshots are available in [Live Demo](livedemo/) and [Remix IDE](remixid/).
