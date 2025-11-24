Collecting workspace information# Task Market

A decentralized job/task marketplace smart contract built on the Stacks blockchain.

## Overview

Task Market is a Clarity smart contract that enables users to post tasks with STX bounties and allows workers to claim and complete tasks to receive payment. The contract uses an escrow mechanism to secure bounties until tasks are completed.

## Features

- **Post Tasks**: Users can create tasks with descriptions and STX bounties
- **Claim Tasks**: Workers can claim available tasks (one worker per task)
- **Complete Tasks**: Assigned workers complete tasks and receive payment
- **Escrow System**: Bounties are held in the contract until task completion
- **Task Tracking**: View task details and contract statistics

## How It Works

### 1. Post a Task
```clarity
(post-task (desc (string-utf8 200)) (bounty uint))
```
A user posts a new task with a description and bounty amount. The bounty is transferred to the contract as escrow.

### 2. Claim a Task
```clarity
(claim-task (id uint))
```
A worker claims an unclaimed task. Only one worker can claim each task.

### 3. Complete a Task
```clarity
(complete-task (id uint))
```
The assigned worker completes the task and receives the bounty payment from the contract.

## Read-Only Functions

- `(get-task (id uint))` - Returns task details if it exists
- `(get-task-count)` - Returns the total number of tasks created
- `(contract-info)` - Returns contract statistics (total tasks and balance)

## Error Codes

| Code | Meaning |
|------|---------|
| `u404` | Task not found |
| `u409` | Task already claimed |
| `u401` | No worker assigned |
| `u403` | Caller is not the assigned worker |
| `u501` | STX transfer failed |

## Smart Contract Location

The Clarity contract is located at task-market.clar.

## Testing

Run the test suite:

```bash
npm test
```

Watch mode with coverage and cost reports:

```bash
npm run test:watch
```

Generate coverage and cost reports:

```bash
npm run test:report
```

See task-market.test.ts for test examples.

## Development

### Prerequisites

- Node.js and npm
- Clarinet CLI

### Setup

```bash
npm install
```

### Available Scripts

- `npm run test` - Run tests once
- `npm run test:report` - Run tests with coverage and costs analysis
- `npm run test:watch` - Watch for changes and re-run tests

