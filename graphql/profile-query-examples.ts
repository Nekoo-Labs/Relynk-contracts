/**
 * Example Usage of Relynk Profile GraphQL Queries
 * This file demonstrates how to use the complete profile queries
 * with the Goldsky endpoint
 * 
 * To use this file, first install graphql-request:
 * npm install graphql-request graphql
 */

// Uncomment the following import when you have graphql-request installed
// import { GraphQLClient } from 'graphql-request';
import {
  PROFILE_GRAPHQL_ENDPOINT,
  QUERY_HEADERS,
  GET_ALL_PROFILE_CREATIONS,
  GET_PROFILE_BY_USERNAME,
  GET_COMPLETE_USER_PROFILE_DATA,
  GET_PLATFORM_STATISTICS,
  TEST_LATEST_PROFILES,
  ProfileCreated,
  PaginationVariables,
  UserVariables,
} from './complete-profile-queries';

// Mock GraphQLClient for TypeScript compilation
// Replace with real import when graphql-request is installed
interface GraphQLClient {
  request(query: string, variables?: any): Promise<any>;
}

declare const GraphQLClient: {
  new (endpoint: string, options?: any): GraphQLClient;
};

// Initialize GraphQL client
const client = new GraphQLClient(PROFILE_GRAPHQL_ENDPOINT, {
  headers: QUERY_HEADERS
});

// ========================================
// BASIC QUERY EXAMPLES
// ========================================

/**
 * Example 1: Get all profiles with pagination
 */
export async function getAllProfiles(first: number = 10, skip: number = 0) {
  try {
    const variables: PaginationVariables = { first, skip };
    const response = await client.request(GET_ALL_PROFILE_CREATIONS, variables);
    
    console.log('All Profiles:', response.profileCreateds);
    return response.profileCreateds as ProfileCreated[];
  } catch (error) {
    console.error('Error fetching all profiles:', error);
    throw error;
  }
}

/**
 * Example 2: Get a specific profile by username
 */
export async function getProfileByUsername(username: string) {
  try {
    const variables = { username };
    const response = await client.request(GET_PROFILE_BY_USERNAME, variables);
    
    console.log(`Profile for ${username}:`, response.profileCreateds);
    return response.profileCreateds[0] as ProfileCreated | undefined;
  } catch (error) {
    console.error(`Error fetching profile for ${username}:`, error);
    throw error;
  }
}

/**
 * Example 3: Get complete user profile data (creation + updates + earnings + fees)
 */
export async function getCompleteUserData(owner: string, username: string) {
  try {
    const variables: UserVariables = { owner, username };
    const response = await client.request(GET_COMPLETE_USER_PROFILE_DATA, variables);
    
    console.log('Complete User Data:', {
      profile: response.profileCreation,
      updates: response.profileUpdates,
      earnings: response.earnings,
      feeConfigs: response.feeConfigs
    });
    
    return response;
  } catch (error) {
    console.error(`Error fetching complete data for ${username}:`, error);
    throw error;
  }
}

/**
 * Example 4: Get platform statistics
 */
export async function getPlatformStats(first: number = 20) {
  try {
    const variables = { first };
    const response = await client.request(GET_PLATFORM_STATISTICS, variables);
    
    console.log('Platform Statistics:', {
      recentProfiles: response.recentProfiles.length,
      recentEarnings: response.recentEarnings.length,
      recentUpdates: response.recentUpdates.length
    });
    
    return response;
  } catch (error) {
    console.error('Error fetching platform stats:', error);
    throw error;
  }
}

/**
 * Example 5: Simple test to verify endpoint connectivity
 */
export async function testConnection() {
  try {
    console.log('Testing connection to Goldsky endpoint...');
    const response = await client.request(TEST_LATEST_PROFILES);
    
    console.log('✅ Connection successful!');
    console.log('Latest 5 profiles:', response.profileCreateds);
    return true;
  } catch (error) {
    console.error('❌ Connection failed:', error);
    return false;
  }
}

// ========================================
// ADVANCED QUERY EXAMPLES
// ========================================

/**
 * Example 6: Search profiles by partial username
 */
export async function searchProfiles(searchTerm: string, limit: number = 10) {
  const SEARCH_PROFILES = `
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
        timestamp_
      }
    }
  `;

  try {
    const variables = { searchTerm, first: limit };
    const response = await client.request(SEARCH_PROFILES, variables);
    
    console.log(`Search results for "${searchTerm}":`, response.profileCreateds);
    return response.profileCreateds;
  } catch (error) {
    console.error(`Error searching for "${searchTerm}":`, error);
    throw error;
  }
}

/**
 * Example 7: Get earnings history for a creator
 */
export async function getCreatorEarnings(creator: string) {
  const GET_CREATOR_EARNINGS = `
    query GetCreatorEarnings($creator: String!) {
      earningsWithdrawns(
        where: { creator: $creator },
        orderBy: timestamp_,
        orderDirection: desc
      ) {
        id
        totalAmount
        creatorAmount
        platformFeeAmount
        token
        timestamp_
        transactionHash_
      }
    }
  `;

  try {
    const variables = { creator };
    const response = await client.request(GET_CREATOR_EARNINGS, variables);
    
    console.log(`Earnings for ${creator}:`, response.earningsWithdrawns);
    return response.earningsWithdrawns;
  } catch (error) {
    console.error(`Error fetching earnings for ${creator}:`, error);
    throw error;
  }
}

/**
 * Example 8: Get profiles created in the last 24 hours
 */
export async function getRecentProfiles(hoursAgo: number = 24) {
  const currentTime = Math.floor(Date.now() / 1000);
  const startTime = currentTime - (hoursAgo * 60 * 60);

  const GET_RECENT_PROFILES = `
    query GetRecentProfiles($startTime: BigInt!) {
      profileCreateds(
        where: { timestamp__gte: $startTime },
        orderBy: timestamp_,
        orderDirection: desc
      ) {
        id
        username
        owner
        ipfsHash
        timestamp_
        block_number
      }
    }
  `;

  try {
    const variables = { startTime: startTime.toString() };
    const response = await client.request(GET_RECENT_PROFILES, variables);
    
    console.log(`Profiles created in last ${hoursAgo} hours:`, response.profileCreateds);
    return response.profileCreateds;
  } catch (error) {
    console.error(`Error fetching recent profiles:`, error);
    throw error;
  }
}

/**
 * Example 9: Get fee configuration updates for a user
 */
export async function getUserFeeConfigs(username: string) {
  const GET_USER_FEE_CONFIGS = `
    query GetUserFeeConfigs($username: String!) {
      profileFeeConfigUpdateds(
        where: { username: $username },
        orderBy: timestamp_,
        orderDirection: desc
      ) {
        id
        useCustomFees
        platformFeePercent
        timestamp_
        transactionHash_
      }
    }
  `;

  try {
    const variables = { username };
    const response = await client.request(GET_USER_FEE_CONFIGS, variables);
    
    console.log(`Fee configs for ${username}:`, response.profileFeeConfigUpdateds);
    return response.profileFeeConfigUpdateds;
  } catch (error) {
    console.error(`Error fetching fee configs for ${username}:`, error);
    throw error;
  }
}

// ========================================
// UTILITY FUNCTIONS
// ========================================

/**
 * Format timestamp for display
 */
function formatTimestamp(timestamp: string): string {
  return new Date(parseInt(timestamp) * 1000).toLocaleString();
}

/**
 * Format token amounts (assuming 18 decimals)
 */
function formatTokenAmount(amount: string, decimals: number = 18): string {
  const value = BigInt(amount) / BigInt(10 ** decimals);
  return value.toString();
}

/**
 * Format fee percentage
 */
function formatFeePercentage(basisPoints: string): string {
  const percentage = (parseInt(basisPoints) / 100).toFixed(2);
  return `${percentage}%`;
}

// ========================================
// DEMO FUNCTION
// ========================================

/**
 * Demo function to showcase all query capabilities
 */
export async function runDemo() {
  console.log('🚀 Starting Relynk Profile GraphQL Demo...\n');

  try {
    // Test connection
    await testConnection();
    console.log('\n' + '='.repeat(50) + '\n');

    // Get latest profiles
    const profiles = await getAllProfiles(5, 0);
    console.log('\n' + '='.repeat(50) + '\n');

    // Get platform stats
    await getPlatformStats(10);
    console.log('\n' + '='.repeat(50) + '\n');

    // Get recent profiles
    await getRecentProfiles(168); // Last 7 days
    console.log('\n' + '='.repeat(50) + '\n');

    // If we have profiles, demo user-specific queries
    if (profiles && profiles.length > 0) {
      const firstProfile = profiles[0];
      
      // Get specific profile
      await getProfileByUsername(firstProfile.username);
      console.log('\n' + '='.repeat(50) + '\n');

      // Get complete user data
      await getCompleteUserData(firstProfile.owner, firstProfile.username);
      console.log('\n' + '='.repeat(50) + '\n');

      // Get creator earnings
      await getCreatorEarnings(firstProfile.owner);
      console.log('\n' + '='.repeat(50) + '\n');
    }

    console.log('✅ Demo completed successfully!');
  } catch (error) {
    console.error('❌ Demo failed:', error);
  }
}

// Uncomment to run demo
// runDemo();
