/**
 * Example Usage of Relynk Processor GraphQL Queries
 * This file demonstrates how to use the complete processor queries
 * with the Goldsky endpoint
 * 
 * To use this file, first install graphql-request:
 * npm install graphql-request graphql
 */

// Uncomment the following import when you have graphql-request installed
// import { GraphQLClient } from 'graphql-request';
import {
  PROCESSOR_GRAPHQL_ENDPOINT,
  QUERY_HEADERS,
  GET_ALL_PAYMENT_PROCESSED,
  GET_COMPLETE_CREATOR_ACTIVITY,
  GET_COMPLETE_BUYER_ACTIVITY,
  GET_PLATFORM_TRANSACTION_STATS,
  GET_LINK_PERFORMANCE,
  TEST_LATEST_PAYMENTS,
  TEST_LATEST_DONATIONS,
  LinkType,
  PaymentProcessed,
  DonationProcessed,
  ContentPurchased,
  ProductPurchased,
  PaginationVariables,
  UserVariables,
  LinkVariables,
  getLinkTypeName,
  formatTokenAmount,
  formatTimestamp,
  formatLinkId
} from './complete-processor-queries';

// Mock GraphQLClient for TypeScript compilation
// Replace with real import when graphql-request is installed
interface GraphQLClient {
  request(query: string, variables?: any): Promise<any>;
}

declare const GraphQLClient: {
  new (endpoint: string, options?: any): GraphQLClient;
};

// Initialize GraphQL client
const client = new GraphQLClient(PROCESSOR_GRAPHQL_ENDPOINT, {
  headers: QUERY_HEADERS
});

// ========================================
// BASIC QUERY EXAMPLES
// ========================================

/**
 * Example 1: Get all payments with pagination
 */
export async function getAllPayments(first: number = 10, skip: number = 0) {
  try {
    const variables: PaginationVariables = { first, skip };
    const response = await client.request(GET_ALL_PAYMENT_PROCESSED, variables);
    
    console.log('All Payments:', response.paymentProcesseds);
    return response.paymentProcesseds as PaymentProcessed[];
  } catch (error) {
    console.error('Error fetching all payments:', error);
    throw error;
  }
}

/**
 * Example 2: Get complete creator activity (all event types)
 */
export async function getCreatorActivity(creator: string, limit: number = 20) {
  try {
    const variables = { creator, first: limit };
    const response = await client.request(GET_COMPLETE_CREATOR_ACTIVITY, variables);
    
    console.log(`Complete activity for creator ${creator}:`, {
      payments: response.payments.length,
      donations: response.donations.length,
      contentSales: response.contentSales.length,
      productSales: response.productSales.length
    });
    
    return response;
  } catch (error) {
    console.error(`Error fetching creator activity for ${creator}:`, error);
    throw error;
  }
}

/**
 * Example 3: Get complete buyer/payer activity
 */
export async function getBuyerActivity(user: string, limit: number = 20) {
  try {
    const variables = { user, first: limit };
    const response = await client.request(GET_COMPLETE_BUYER_ACTIVITY, variables);
    
    console.log(`Complete activity for user ${user}:`, {
      paymentsMade: response.paymentsMade.length,
      donationsMade: response.donationsMade.length,
      contentPurchases: response.contentPurchases.length,
      productPurchases: response.productPurchases.length
    });
    
    return response;
  } catch (error) {
    console.error(`Error fetching buyer activity for ${user}:`, error);
    throw error;
  }
}

/**
 * Example 4: Get platform transaction statistics
 */
export async function getPlatformStats(limit: number = 50) {
  try {
    const variables = { first: limit };
    const response = await client.request(GET_PLATFORM_TRANSACTION_STATS, variables);
    
    console.log('Platform Transaction Statistics:', {
      recentPayments: response.recentPayments.length,
      recentDonations: response.recentDonations.length,
      recentContentSales: response.recentContentSales.length,
      recentProductSales: response.recentProductSales.length
    });
    
    return response;
  } catch (error) {
    console.error('Error fetching platform stats:', error);
    throw error;
  }
}

/**
 * Example 5: Get link performance analytics
 */
export async function getLinkAnalytics(linkId: string) {
  try {
    const variables: LinkVariables = { linkId };
    const response = await client.request(GET_LINK_PERFORMANCE, variables);
    
    console.log(`Performance analytics for link ${formatLinkId(linkId)}:`, {
      totalPayments: response.linkPayments.length,
      totalDonations: response.linkDonations.length,
      totalContentPurchases: response.linkContentPurchases.length,
      totalProductPurchases: response.linkProductPurchases.length
    });
    
    return response;
  } catch (error) {
    console.error(`Error fetching link analytics for ${linkId}:`, error);
    throw error;
  }
}

/**
 * Example 6: Simple connectivity test
 */
export async function testConnection() {
  try {
    console.log('Testing connection to Goldsky processor endpoint...');
    const response = await client.request(TEST_LATEST_PAYMENTS);
    
    console.log('✅ Connection successful!');
    console.log('Latest 5 payments:', response.paymentProcesseds);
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
 * Example 7: Get donations with messages
 */
export async function getDonationsWithMessages(creator?: string, limit: number = 20) {
  const GET_DONATIONS_WITH_MESSAGES = `
    query GetDonationsWithMessages($creator: String, $first: Int!) {
      donationProcesseds(
        where: ${creator ? '{ creator: $creator }' : '{}'},
        orderBy: timestamp_,
        orderDirection: desc,
        first: $first
      ) {
        id
        linkId
        donor
        creator
        amount
        token
        message
        timestamp_
        transactionHash_
      }
    }
  `;

  try {
    const variables = creator ? { creator, first: limit } : { first: limit };
    const response = await client.request(GET_DONATIONS_WITH_MESSAGES, variables);
    
    const donationsWithMessages = response.donationProcesseds.filter(
      (donation: DonationProcessed) => donation.message && donation.message.trim() !== ''
    );
    
    console.log(`Donations with messages ${creator ? `for ${creator}` : ''}:`, donationsWithMessages);
    return donationsWithMessages;
  } catch (error) {
    console.error('Error fetching donations with messages:', error);
    throw error;
  }
}

/**
 * Example 8: Get transactions by link type
 */
export async function getTransactionsByType(linkType: LinkType, limit: number = 20) {
  const GET_PAYMENTS_BY_TYPE = `
    query GetPaymentsByType($linkType: Int!, $first: Int!) {
      paymentProcesseds(
        where: { linkType: $linkType },
        orderBy: timestamp_,
        orderDirection: desc,
        first: $first
      ) {
        id
        linkId
        payer
        creator
        linkType
        amount
        token
        timestamp_
        transactionHash_
      }
    }
  `;

  try {
    const variables = { linkType, first: limit };
    const response = await client.request(GET_PAYMENTS_BY_TYPE, variables);
    
    console.log(`${getLinkTypeName(linkType)} transactions:`, response.paymentProcesseds);
    return response.paymentProcesseds;
  } catch (error) {
    console.error(`Error fetching ${getLinkTypeName(linkType)} transactions:`, error);
    throw error;
  }
}

/**
 * Example 9: Get recent transactions in time range
 */
export async function getRecentTransactions(hoursAgo: number = 24, limit: number = 50) {
  const currentTime = Math.floor(Date.now() / 1000);
  const startTime = currentTime - (hoursAgo * 60 * 60);

  const GET_RECENT_TRANSACTIONS = `
    query GetRecentTransactions($startTime: BigInt!, $first: Int!) {
      payments: paymentProcesseds(
        where: { timestamp__gte: $startTime },
        orderBy: timestamp_,
        orderDirection: desc,
        first: $first
      ) {
        id
        linkId
        creator
        payer
        linkType
        amount
        token
        timestamp_
      }
      
      donations: donationProcesseds(
        where: { timestamp__gte: $startTime },
        orderBy: timestamp_,
        orderDirection: desc,
        first: $first
      ) {
        id
        linkId
        creator
        donor
        amount
        token
        timestamp_
      }
    }
  `;

  try {
    const variables = { startTime: startTime.toString(), first: limit };
    const response = await client.request(GET_RECENT_TRANSACTIONS, variables);
    
    console.log(`Transactions in last ${hoursAgo} hours:`, {
      payments: response.payments.length,
      donations: response.donations.length
    });
    
    return response;
  } catch (error) {
    console.error('Error fetching recent transactions:', error);
    throw error;
  }
}

/**
 * Example 10: Get top performers (creators with highest volumes)
 */
export async function getTopPerformers(limit: number = 10) {
  const GET_TOP_PERFORMERS = `
    query GetTopPerformers($first: Int!) {
      topPayments: paymentProcesseds(
        orderBy: amount,
        orderDirection: desc,
        first: $first
      ) {
        creator
        amount
        token
        linkType
        timestamp_
      }
      
      topDonations: donationProcesseds(
        orderBy: amount,
        orderDirection: desc,
        first: $first
      ) {
        creator
        amount
        token
        timestamp_
      }
    }
  `;

  try {
    const variables = { first: limit };
    const response = await client.request(GET_TOP_PERFORMERS, variables);
    
    console.log('Top performing creators:', {
      topPaymentCreators: response.topPayments,
      topDonationCreators: response.topDonations
    });
    
    return response;
  } catch (error) {
    console.error('Error fetching top performers:', error);
    throw error;
  }
}

// ========================================
// ANALYTICS HELPER FUNCTIONS
// ========================================

/**
 * Calculate total volume for a creator
 */
export function calculateCreatorVolume(creatorActivity: any): { 
  totalVolume: bigint, 
  paymentVolume: bigint, 
  donationVolume: bigint,
  contentVolume: bigint,
  productVolume: bigint 
} {
  let totalVolume = BigInt(0);
  let paymentVolume = BigInt(0);
  let donationVolume = BigInt(0);
  let contentVolume = BigInt(0);
  let productVolume = BigInt(0);

  // Sum payments
  creatorActivity.payments?.forEach((payment: PaymentProcessed) => {
    const amount = BigInt(payment.amount);
    paymentVolume += amount;
    totalVolume += amount;
  });

  // Sum donations
  creatorActivity.donations?.forEach((donation: DonationProcessed) => {
    const amount = BigInt(donation.amount);
    donationVolume += amount;
    totalVolume += amount;
  });

  // Sum content sales
  creatorActivity.contentSales?.forEach((sale: ContentPurchased) => {
    const amount = BigInt(sale.amount);
    contentVolume += amount;
    totalVolume += amount;
  });

  // Sum product sales
  creatorActivity.productSales?.forEach((sale: ProductPurchased) => {
    const amount = BigInt(sale.amount);
    productVolume += amount;
    totalVolume += amount;
  });

  return {
    totalVolume,
    paymentVolume,
    donationVolume,
    contentVolume,
    productVolume
  };
}

/**
 * Get transaction count summary
 */
export function getTransactionSummary(activity: any): {
  totalTransactions: number;
  paymentCount: number;
  donationCount: number;
  contentCount: number;
  productCount: number;
} {
  return {
    totalTransactions: (activity.payments?.length || 0) + 
                      (activity.donations?.length || 0) + 
                      (activity.contentSales?.length || 0) + 
                      (activity.productSales?.length || 0),
    paymentCount: activity.payments?.length || 0,
    donationCount: activity.donations?.length || 0,
    contentCount: activity.contentSales?.length || 0,
    productCount: activity.productSales?.length || 0
  };
}

/**
 * Format link performance data
 */
export function formatLinkPerformance(linkData: any): {
  linkId: string;
  totalRevenue: bigint;
  totalTransactions: number;
  uniqueUsers: number;
  breakdown: any;
} {
  const allTransactions = [
    ...(linkData.linkPayments || []),
    ...(linkData.linkDonations || []),
    ...(linkData.linkContentPurchases || []),
    ...(linkData.linkProductPurchases || [])
  ];

  const totalRevenue = allTransactions.reduce((sum, tx) => sum + BigInt(tx.amount), BigInt(0));
  const uniqueUsers = new Set(allTransactions.map(tx => tx.payer || tx.donor || tx.buyer)).size;

  return {
    linkId: linkData.linkPayments?.[0]?.linkId || linkData.linkDonations?.[0]?.linkId || 'unknown',
    totalRevenue,
    totalTransactions: allTransactions.length,
    uniqueUsers,
    breakdown: {
      payments: linkData.linkPayments?.length || 0,
      donations: linkData.linkDonations?.length || 0,
      contentPurchases: linkData.linkContentPurchases?.length || 0,
      productPurchases: linkData.linkProductPurchases?.length || 0
    }
  };
}

// ========================================
// DEMO FUNCTION
// ========================================

/**
 * Demo function to showcase all processor query capabilities
 */
export async function runProcessorDemo() {
  console.log('🚀 Starting Relynk Processor GraphQL Demo...\n');

  try {
    // Test connection
    await testConnection();
    console.log('\n' + '='.repeat(50) + '\n');

    // Get latest payments
    const payments = await getAllPayments(5, 0);
    console.log('\n' + '='.repeat(50) + '\n');

    // Get platform stats
    await getPlatformStats(20);
    console.log('\n' + '='.repeat(50) + '\n');

    // Get recent transactions
    await getRecentTransactions(168); // Last 7 days
    console.log('\n' + '='.repeat(50) + '\n');

    // Get donations with messages
    await getDonationsWithMessages(undefined, 10);
    console.log('\n' + '='.repeat(50) + '\n');

    // If we have payments, demo user-specific queries
    if (payments && payments.length > 0) {
      const firstPayment = payments[0];
      
      // Get creator activity
      await getCreatorActivity(firstPayment.creator, 10);
      console.log('\n' + '='.repeat(50) + '\n');

      // Get buyer activity
      await getBuyerActivity(firstPayment.payer, 10);
      console.log('\n' + '='.repeat(50) + '\n');

      // Get link analytics
      await getLinkAnalytics(firstPayment.linkId);
      console.log('\n' + '='.repeat(50) + '\n');
    }

    // Get transactions by type
    await getTransactionsByType(LinkType.DONATION, 5);
    console.log('\n' + '='.repeat(50) + '\n');

    // Get top performers
    await getTopPerformers(5);
    console.log('\n' + '='.repeat(50) + '\n');

    console.log('✅ Processor demo completed successfully!');
  } catch (error) {
    console.error('❌ Processor demo failed:', error);
  }
}

// Export all functions for easy importing
export {
  client as processorGraphqlClient
};

// Uncomment to run demo
// runProcessorDemo();
