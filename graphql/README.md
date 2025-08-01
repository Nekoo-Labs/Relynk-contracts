# Relynk Profile GraphQL Queries

Complete GraphQL queries for the Relynk Profile Registry on Goldsky.

## Endpoint
```
https://api.goldsky.com/api/public/project_cm65wvklocpxs01yrgj0l4mag/subgraphs/relynk-profile/1.0.0/gn
```

## Files

- **`profile-queries.graphql`** - Complete GraphQL queries in `.graphql` format
- **`complete-profile-queries.ts`** - TypeScript definitions and all queries
- **`profile-query-examples.ts`** - Usage examples and helper functions

## Quick Start

### 1. Using GraphQL directly

```graphql
# Test query to get latest 5 profiles
query TestLatestProfiles {
  profileCreateds(first: 5, orderBy: timestamp_, orderDirection: desc) {
    id
    username
    owner
    timestamp_
  }
}
```

### 2. Using TypeScript/JavaScript

```typescript
import { GraphQLClient } from 'graphql-request';
import { GET_ALL_PROFILE_CREATIONS, PROFILE_GRAPHQL_ENDPOINT } from './complete-profile-queries';

const client = new GraphQLClient(PROFILE_GRAPHQL_ENDPOINT);

// Get all profiles with pagination
async function getAllProfiles() {
  const response = await client.request(GET_ALL_PROFILE_CREATIONS, {
    first: 10,
    skip: 0
  });
  return response.profileCreateds;
}
```

### 3. Using curl

```bash
curl -X POST \
  https://api.goldsky.com/api/public/project_cm65wvklocpxs01yrgj0l4mag/subgraphs/relynk-profile/1.0.0/gn \
  -H "Content-Type: application/json" \
  -d '{
    "query": "{ profileCreateds(first: 5, orderBy: timestamp_, orderDirection: desc) { id username owner timestamp_ } }"
  }'
```

## Available Queries

### Profile Creation Events
- `GET_ALL_PROFILE_CREATIONS` - Get all profiles with pagination
- `GET_PROFILE_BY_USERNAME` - Get specific profile by username
- `GET_PROFILES_BY_OWNER` - Get profiles by owner address
- `SEARCH_PROFILES_BY_USERNAME` - Search profiles by partial username

### Profile Updates
- `GET_ALL_PROFILE_UPDATES` - Get all profile updates
- `GET_PROFILE_UPDATES_BY_USERNAME` - Get updates for specific username
- `GET_PROFILE_UPDATES_BY_OWNER` - Get updates by owner

### Earnings & Withdrawals
- `GET_ALL_EARNINGS_WITHDRAWALS` - Get all earnings withdrawals
- `GET_EARNINGS_WITHDRAWALS_BY_CREATOR` - Get withdrawals by creator
- `GET_EARNINGS_WITHDRAWALS_BY_TOKEN` - Get withdrawals by token

### Fee Configurations
- `GET_ALL_FEE_CONFIG_UPDATES` - Get all fee config updates
- `GET_FEE_CONFIG_UPDATES_BY_USERNAME` - Get fee configs by username

### Analytics
- `GET_PLATFORM_STATISTICS` - Get platform statistics
- `GET_TOP_CREATORS_BY_EARNINGS` - Get top creators by earnings
- `GET_PROFILES_IN_TIME_RANGE` - Time-based profile analytics
- `GET_EARNINGS_IN_TIME_RANGE` - Time-based earnings analytics

### Comprehensive Queries
- `GET_COMPLETE_USER_PROFILE_DATA` - All user data in one query

## Installation

To use the TypeScript examples:

```bash
npm install graphql-request graphql
```

## Example Variables

```typescript
// Pagination
{ "first": 10, "skip": 0 }

// User queries
{ 
  "owner": "0x1234567890123456789012345678901234567890",
  "username": "johndoe"
}

// Time range (Unix timestamps)
{ 
  "startTime": "1640995200",
  "endTime": "1641081600"
}

// Token queries
{ "token": "0xA0b86a33E6441B8Ff8c9d1e28A50B5E9D9B3b2E2" }
```

## Events Schema

The subgraph indexes these ProfileRegistry events:

- **ProfileCreated** - When a new profile is created
- **ProfileUpdated** - When profile metadata is updated
- **ProfileFeeConfigUpdated** - When fee configuration changes
- **EarningsWithdrawn** - When creators withdraw earnings
- **PlatformFeeUpdated** - When platform fees change (admin)
- **OwnershipTransferred** - When contract ownership changes (admin)

## Common Query Patterns

### Get User Profile with All History
```graphql
query GetUserData($owner: String!, $username: String!) {
  profileCreation: profileCreateds(where: { owner: $owner }) {
    id username ipfsHash timestamp_
  }
  profileUpdates: profileUpdateds(where: { owner: $owner }, orderBy: timestamp_, orderDirection: desc) {
    id newIpfsHash timestamp_
  }
  earnings: earningsWithdrawns(where: { creator: $owner }, orderBy: timestamp_, orderDirection: desc) {
    id totalAmount creatorAmount token timestamp_
  }
}
```

### Search and Pagination
```graphql
query SearchAndPaginate($searchTerm: String!, $first: Int!, $skip: Int!) {
  profileCreateds(
    where: { username_contains: $searchTerm }
    first: $first
    skip: $skip
    orderBy: timestamp_
    orderDirection: desc
  ) {
    id username owner timestamp_
  }
}
```

### Recent Activity Dashboard
```graphql
query RecentActivity($timeThreshold: BigInt!) {
  recentProfiles: profileCreateds(where: { timestamp__gte: $timeThreshold }, first: 10) {
    username timestamp_
  }
  recentEarnings: earningsWithdrawns(where: { timestamp__gte: $timeThreshold }, first: 10) {
    creator totalAmount timestamp_
  }
}
```

## Support

For questions about the Relynk project or these queries, please check the main project documentation.
