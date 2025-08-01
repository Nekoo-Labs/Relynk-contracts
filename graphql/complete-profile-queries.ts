/**
 * Complete GraphQL Queries for Relynk Profile Registry
 * Endpoint: https://api.goldsky.com/api/public/project_cm65wvklocpxs01yrgj0l4mag/subgraphs/relynk-profile/1.0.0/gn
 * 
 * This file contains TypeScript definitions and complete GraphQL queries
 * for all ProfileRegistry contract events and operations
 */

import { gql } from 'graphql-request';

// ========================================
// TYPE DEFINITIONS
// ========================================

export interface ProfileCreated {
  id: string;
  owner: string;
  username: string;
  ipfsHash: string;
  timestampParam: string;
  block_number: string;
  timestamp_: string;
  transactionHash_: string;
  contractId_: string;
}

export interface ProfileUpdated {
  id: string;
  owner: string;
  username: string;
  newIpfsHash: string;
  timestampParam: string;
  block_number: string;
  timestamp_: string;
  transactionHash_: string;
  contractId_: string;
}

export interface ProfileFeeConfigUpdated {
  id: string;
  owner: string;
  username: string;
  useCustomFees: boolean;
  platformFeePercent: string;
  block_number: string;
  timestamp_: string;
  transactionHash_: string;
  contractId_: string;
}

export interface EarningsWithdrawn {
  id: string;
  creator: string;
  totalAmount: string;
  creatorAmount: string;
  platformFeeAmount: string;
  token: string;
  block_number: string;
  timestamp_: string;
  transactionHash_: string;
  contractId_: string;
}

export interface PlatformFeeUpdated {
  id: string;
  oldFee: string;
  newFee: string;
  block_number: string;
  timestamp_: string;
  transactionHash_: string;
  contractId_: string;
}

export interface OwnershipTransferred {
  id: string;
  previousOwner: string;
  newOwner: string;
  block_number: string;
  timestamp_: string;
  transactionHash_: string;
  contractId_: string;
}

// ========================================
// PROFILE CREATION QUERIES
// ========================================

export const GET_ALL_PROFILE_CREATIONS = gql`
  query GetAllProfileCreations($first: Int!, $skip: Int!) {
    profileCreateds(first: $first, skip: $skip, orderBy: timestamp_, orderDirection: desc) {
      id
      owner
      username
      ipfsHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PROFILE_BY_USERNAME = gql`
  query GetProfileByUsername($username: String!) {
    profileCreateds(where: { username: $username }) {
      id
      owner
      username
      ipfsHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PROFILES_BY_OWNER = gql`
  query GetProfilesByOwner($owner: String!) {
    profileCreateds(where: { owner: $owner }) {
      id
      owner
      username
      ipfsHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const SEARCH_PROFILES_BY_USERNAME = gql`
  query SearchProfilesByUsername($searchTerm: String!, $first: Int!) {
    profileCreateds(
      where: { username_contains: $searchTerm },
      first: $first,
      orderBy: timestamp_,
      orderDirection: desc
    ) {
      id
      username
      owner
      ipfsHash
      timestampParam
      block_number
      timestamp_
    }
  }
`;

// ========================================
// PROFILE UPDATE QUERIES
// ========================================

export const GET_ALL_PROFILE_UPDATES = gql`
  query GetAllProfileUpdates($first: Int!, $skip: Int!) {
    profileUpdateds(first: $first, skip: $skip, orderBy: timestamp_, orderDirection: desc) {
      id
      owner
      username
      newIpfsHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PROFILE_UPDATES_BY_USERNAME = gql`
  query GetProfileUpdatesByUsername($username: String!) {
    profileUpdateds(where: { username: $username }, orderBy: timestamp_, orderDirection: desc) {
      id
      owner
      username
      newIpfsHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PROFILE_UPDATES_BY_OWNER = gql`
  query GetProfileUpdatesByOwner($owner: String!) {
    profileUpdateds(where: { owner: $owner }, orderBy: timestamp_, orderDirection: desc) {
      id
      owner
      username
      newIpfsHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

// ========================================
// EARNINGS WITHDRAWAL QUERIES
// ========================================

export const GET_ALL_EARNINGS_WITHDRAWALS = gql`
  query GetAllEarningsWithdrawals($first: Int!, $skip: Int!) {
    earningsWithdrawns(first: $first, skip: $skip, orderBy: timestamp_, orderDirection: desc) {
      id
      creator
      totalAmount
      creatorAmount
      platformFeeAmount
      token
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_EARNINGS_WITHDRAWALS_BY_CREATOR = gql`
  query GetEarningsWithdrawalsByCreator($creator: String!) {
    earningsWithdrawns(where: { creator: $creator }, orderBy: timestamp_, orderDirection: desc) {
      id
      creator
      totalAmount
      creatorAmount
      platformFeeAmount
      token
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_EARNINGS_WITHDRAWALS_BY_TOKEN = gql`
  query GetEarningsWithdrawalsByToken($token: String!) {
    earningsWithdrawns(where: { token: $token }, orderBy: timestamp_, orderDirection: desc) {
      id
      creator
      totalAmount
      creatorAmount
      platformFeeAmount
      token
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

// ========================================
// PROFILE FEE CONFIG QUERIES
// ========================================

export const GET_ALL_FEE_CONFIG_UPDATES = gql`
  query GetAllFeeConfigUpdates($first: Int!, $skip: Int!) {
    profileFeeConfigUpdateds(first: $first, skip: $skip, orderBy: timestamp_, orderDirection: desc) {
      id
      owner
      username
      useCustomFees
      platformFeePercent
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_FEE_CONFIG_UPDATES_BY_USERNAME = gql`
  query GetFeeConfigUpdatesByUsername($username: String!) {
    profileFeeConfigUpdateds(where: { username: $username }, orderBy: timestamp_, orderDirection: desc) {
      id
      owner
      username
      useCustomFees
      platformFeePercent
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_FEE_CONFIG_UPDATES_BY_OWNER = gql`
  query GetFeeConfigUpdatesByOwner($owner: String!) {
    profileFeeConfigUpdateds(where: { owner: $owner }, orderBy: timestamp_, orderDirection: desc) {
      id
      owner
      username
      useCustomFees
      platformFeePercent
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

// ========================================
// PLATFORM ADMINISTRATION QUERIES
// ========================================

export const GET_PLATFORM_FEE_UPDATES = gql`
  query GetPlatformFeeUpdates($first: Int!) {
    platformFeeUpdateds(first: $first, orderBy: timestamp_, orderDirection: desc) {
      id
      oldFee
      newFee
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_OWNERSHIP_TRANSFERS = gql`
  query GetOwnershipTransfers($first: Int!) {
    ownershipTransferreds(first: $first, orderBy: timestamp_, orderDirection: desc) {
      id
      previousOwner
      newOwner
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

// ========================================
// COMPREHENSIVE USER DASHBOARD QUERY
// ========================================

export const GET_COMPLETE_USER_PROFILE_DATA = gql`
  query GetCompleteUserProfileData($owner: String!, $username: String!) {
    # Profile creation
    profileCreation: profileCreateds(where: { owner: $owner }) {
      id
      owner
      username
      ipfsHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
    }
    
    # Profile updates history
    profileUpdates: profileUpdateds(
      where: { owner: $owner }, 
      orderBy: timestamp_, 
      orderDirection: desc,
      first: 10
    ) {
      id
      newIpfsHash
      timestampParam
      timestamp_
      transactionHash_
      block_number
    }
    
    # Earnings withdrawals history
    earnings: earningsWithdrawns(
      where: { creator: $owner },
      orderBy: timestamp_,
      orderDirection: desc,
      first: 20
    ) {
      id
      totalAmount
      creatorAmount
      platformFeeAmount
      token
      timestamp_
      transactionHash_
      block_number
    }
    
    # Fee configuration history
    feeConfigs: profileFeeConfigUpdateds(
      where: { username: $username },
      orderBy: timestamp_,
      orderDirection: desc,
      first: 5
    ) {
      id
      useCustomFees
      platformFeePercent
      timestamp_
      transactionHash_
      block_number
    }
  }
`;

// ========================================
// ANALYTICS & STATISTICS QUERIES
// ========================================

export const GET_PLATFORM_STATISTICS = gql`
  query GetPlatformStatistics($first: Int!) {
    # Recent profiles created
    recentProfiles: profileCreateds(
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      username
      owner
      timestamp_
      block_number
    }
    
    # Recent earnings withdrawals
    recentEarnings: earningsWithdrawns(
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      creator
      totalAmount
      creatorAmount
      platformFeeAmount
      token
      timestamp_
    }
    
    # Recent profile updates
    recentUpdates: profileUpdateds(
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      username
      owner
      timestamp_
    }
  }
`;

export const GET_TOP_CREATORS_BY_EARNINGS = gql`
  query GetTopCreatorsByEarnings($first: Int!) {
    earningsWithdrawns(orderBy: totalAmount, orderDirection: desc, first: $first) {
      id
      creator
      totalAmount
      creatorAmount
      platformFeeAmount
      token
      timestamp_
      transactionHash_
    }
  }
`;

// ========================================
// TIME-BASED ANALYTICS QUERIES
// ========================================

export const GET_PROFILES_IN_TIME_RANGE = gql`
  query GetProfilesInTimeRange($startTime: BigInt!, $endTime: BigInt!, $first: Int!) {
    profileCreateds(
      where: { 
        timestamp__gte: $startTime,
        timestamp__lte: $endTime
      },
      orderBy: timestamp_,
      orderDirection: asc,
      first: $first
    ) {
      id
      username
      owner
      timestamp_
      block_number
      ipfsHash
    }
  }
`;

export const GET_EARNINGS_IN_TIME_RANGE = gql`
  query GetEarningsInTimeRange($startTime: BigInt!, $endTime: BigInt!, $first: Int!) {
    earningsWithdrawns(
      where: {
        timestamp__gte: $startTime,
        timestamp__lte: $endTime
      },
      orderBy: timestamp_,
      orderDirection: asc,
      first: $first
    ) {
      id
      creator
      totalAmount
      creatorAmount
      platformFeeAmount
      token
      timestamp_
      transactionHash_
    }
  }
`;

export const GET_PROFILE_UPDATES_IN_TIME_RANGE = gql`
  query GetProfileUpdatesInTimeRange($startTime: BigInt!, $endTime: BigInt!, $first: Int!) {
    profileUpdateds(
      where: {
        timestamp__gte: $startTime,
        timestamp__lte: $endTime
      },
      orderBy: timestamp_,
      orderDirection: asc,
      first: $first
    ) {
      id
      owner
      username
      newIpfsHash
      timestamp_
      transactionHash_
    }
  }
`;

// ========================================
// REAL-TIME SUBSCRIPTION QUERIES
// ========================================

export const SUBSCRIBE_TO_NEW_PROFILES = gql`
  subscription OnNewProfiles {
    profileCreateds(orderBy: timestamp_, orderDirection: desc) {
      id
      owner
      username
      ipfsHash
      timestamp_
      transactionHash_
    }
  }
`;

export const SUBSCRIBE_TO_EARNINGS_WITHDRAWALS = gql`
  subscription OnEarningsWithdrawals {
    earningsWithdrawns(orderBy: timestamp_, orderDirection: desc) {
      id
      creator
      totalAmount
      creatorAmount
      platformFeeAmount
      token
      timestamp_
      transactionHash_
    }
  }
`;

export const SUBSCRIBE_TO_PROFILE_UPDATES = gql`
  subscription OnProfileUpdates {
    profileUpdateds(orderBy: timestamp_, orderDirection: desc) {
      id
      owner
      username
      newIpfsHash
      timestamp_
      transactionHash_
    }
  }
`;

export const SUBSCRIBE_TO_FEE_CONFIG_UPDATES = gql`
  subscription OnFeeConfigUpdates {
    profileFeeConfigUpdateds(orderBy: timestamp_, orderDirection: desc) {
      id
      owner
      username
      useCustomFees
      platformFeePercent
      timestamp_
      transactionHash_
    }
  }
`;

// ========================================
// SIMPLE TEST QUERIES
// ========================================

export const TEST_LATEST_PROFILES = gql`
  query TestLatestProfiles {
    profileCreateds(first: 5, orderBy: timestamp_, orderDirection: desc) {
      id
      username
      owner
      timestamp_
    }
  }
`;

export const TEST_LATEST_EARNINGS = gql`
  query TestLatestEarnings {
    earningsWithdrawns(first: 5, orderBy: timestamp_, orderDirection: desc) {
      id
      creator
      totalAmount
      timestamp_
    }
  }
`;

export const TEST_LATEST_UPDATES = gql`
  query TestLatestUpdates {
    profileUpdateds(first: 5, orderBy: timestamp_, orderDirection: desc) {
      id
      username
      owner
      timestamp_
    }
  }
`;

// ========================================
// UTILITY FUNCTIONS FOR QUERY EXECUTION
// ========================================

export interface QueryVariables {
  [key: string]: any;
}

export interface PaginationVariables {
  first: number;
  skip: number;
}

export interface TimeRangeVariables {
  startTime: string;
  endTime: string;
  first?: number;
}

export interface UserVariables {
  owner?: string;
  username?: string;
  creator?: string;
}

export interface TokenVariables {
  token: string;
}

// Example usage variables
export const exampleVariables = {
  pagination: {
    first: 10,
    skip: 0
  } as PaginationVariables,
  
  userQuery: {
    owner: "0x1234567890123456789012345678901234567890",
    username: "johndoe"
  } as UserVariables,
  
  timeRange: {
    startTime: "1640995200", // Unix timestamp
    endTime: "1641081600",   // Unix timestamp
    first: 100
  } as TimeRangeVariables,
  
  tokenQuery: {
    token: "0xA0b86a33E6441B8Ff8c9d1e28A50B5E9D9B3b2E2"
  } as TokenVariables
};

// ========================================
// ENDPOINT CONFIGURATION
// ========================================

export const PROFILE_GRAPHQL_ENDPOINT = "https://api.goldsky.com/api/public/project_cm65wvklocpxs01yrgj0l4mag/subgraphs/relynk-profile/1.0.0/gn";

export const QUERY_HEADERS = {
  'Content-Type': 'application/json',
  'Accept': 'application/json'
};
