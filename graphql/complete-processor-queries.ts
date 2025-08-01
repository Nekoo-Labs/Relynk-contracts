/**
 * Complete GraphQL Queries for Relynk Processor
 * Endpoint: https://api.goldsky.com/api/public/project_cm65wvklocpxs01yrgj0l4mag/subgraphs/relynk-processor/1.0.0/gn
 * 
 * This file contains TypeScript definitions and complete GraphQL queries
 * for all RelynkProcessor contract events and operations
 * 
 * To use this file, first install graphql-request:
 * npm install graphql-request graphql
 */

// Uncomment the following import when you have graphql-request installed
// import { gql } from 'graphql-request';

// Mock gql function for TypeScript compilation
// Replace with real import when graphql-request is installed
declare const gql: (template: TemplateStringsArray) => string;

// ========================================
// TYPE DEFINITIONS
// ========================================

export enum LinkType {
  PAYMENT = 0,
  DONATION = 1,
  PRODUCT = 2,
  CONTENT = 3
}

export interface PaymentProcessed {
  id: string;
  linkId: string;
  payer: string;
  creator: string;
  linkType: number;
  amount: string;
  token: string;
  timestampParam: string;
  block_number: string;
  timestamp_: string;
  transactionHash_: string;
  contractId_: string;
}

export interface DonationProcessed {
  id: string;
  linkId: string;
  donor: string;
  creator: string;
  amount: string;
  platformFee: string;
  token: string;
  message: string;
  timestampParam: string;
  block_number: string;
  timestamp_: string;
  transactionHash_: string;
  contractId_: string;
}

export interface ContentPurchased {
  id: string;
  linkId: string;
  buyer: string;
  creator: string;
  amount: string;
  token: string;
  contentHash: string;
  timestampParam: string;
  block_number: string;
  timestamp_: string;
  transactionHash_: string;
  contractId_: string;
}

export interface ProductPurchased {
  id: string;
  linkId: string;
  buyer: string;
  creator: string;
  amount: string;
  token: string;
  productData: string;
  timestampParam: string;
  block_number: string;
  timestamp_: string;
  transactionHash_: string;
  contractId_: string;
}

// ========================================
// PAYMENT PROCESSED QUERIES
// ========================================

export const GET_ALL_PAYMENT_PROCESSED = gql`
  query GetAllPaymentProcessed($first: Int!, $skip: Int!) {
    paymentProcesseds(first: $first, skip: $skip, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      payer
      creator
      linkType
      amount
      token
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PAYMENTS_BY_LINK_ID = gql`
  query GetPaymentsByLinkId($linkId: String!) {
    paymentProcesseds(where: { linkId: $linkId }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      payer
      creator
      linkType
      amount
      token
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PAYMENTS_BY_PAYER = gql`
  query GetPaymentsByPayer($payer: String!) {
    paymentProcesseds(where: { payer: $payer }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      payer
      creator
      linkType
      amount
      token
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PAYMENTS_BY_CREATOR = gql`
  query GetPaymentsByCreator($creator: String!) {
    paymentProcesseds(where: { creator: $creator }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      payer
      creator
      linkType
      amount
      token
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PAYMENTS_BY_LINK_TYPE = gql`
  query GetPaymentsByLinkType($linkType: Int!) {
    paymentProcesseds(where: { linkType: $linkType }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      payer
      creator
      linkType
      amount
      token
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PAYMENTS_BY_TOKEN = gql`
  query GetPaymentsByToken($token: String!) {
    paymentProcesseds(where: { token: $token }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      payer
      creator
      linkType
      amount
      token
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

// ========================================
// DONATION PROCESSED QUERIES
// ========================================

export const GET_ALL_DONATION_PROCESSED = gql`
  query GetAllDonationProcessed($first: Int!, $skip: Int!) {
    donationProcesseds(first: $first, skip: $skip, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      donor
      creator
      amount
      platformFee
      token
      message
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_DONATIONS_BY_LINK_ID = gql`
  query GetDonationsByLinkId($linkId: String!) {
    donationProcesseds(where: { linkId: $linkId }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      donor
      creator
      amount
      platformFee
      token
      message
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_DONATIONS_BY_DONOR = gql`
  query GetDonationsByDonor($donor: String!) {
    donationProcesseds(where: { donor: $donor }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      donor
      creator
      amount
      platformFee
      token
      message
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_DONATIONS_BY_CREATOR = gql`
  query GetDonationsByCreator($creator: String!) {
    donationProcesseds(where: { creator: $creator }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      donor
      creator
      amount
      platformFee
      token
      message
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_DONATIONS_BY_TOKEN = gql`
  query GetDonationsByToken($token: String!) {
    donationProcesseds(where: { token: $token }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      donor
      creator
      amount
      platformFee
      token
      message
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

// ========================================
// CONTENT PURCHASED QUERIES
// ========================================

export const GET_ALL_CONTENT_PURCHASED = gql`
  query GetAllContentPurchased($first: Int!, $skip: Int!) {
    contentPurchaseds(first: $first, skip: $skip, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      contentHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_CONTENT_PURCHASES_BY_LINK_ID = gql`
  query GetContentPurchasesByLinkId($linkId: String!) {
    contentPurchaseds(where: { linkId: $linkId }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      contentHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_CONTENT_PURCHASES_BY_BUYER = gql`
  query GetContentPurchasesByBuyer($buyer: String!) {
    contentPurchaseds(where: { buyer: $buyer }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      contentHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_CONTENT_PURCHASES_BY_CREATOR = gql`
  query GetContentPurchasesByCreator($creator: String!) {
    contentPurchaseds(where: { creator: $creator }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      contentHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_CONTENT_PURCHASES_BY_TOKEN = gql`
  query GetContentPurchasesByToken($token: String!) {
    contentPurchaseds(where: { token: $token }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      contentHash
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

// ========================================
// PRODUCT PURCHASED QUERIES
// ========================================

export const GET_ALL_PRODUCT_PURCHASED = gql`
  query GetAllProductPurchased($first: Int!, $skip: Int!) {
    productPurchaseds(first: $first, skip: $skip, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      productData
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PRODUCT_PURCHASES_BY_LINK_ID = gql`
  query GetProductPurchasesByLinkId($linkId: String!) {
    productPurchaseds(where: { linkId: $linkId }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      productData
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PRODUCT_PURCHASES_BY_BUYER = gql`
  query GetProductPurchasesByBuyer($buyer: String!) {
    productPurchaseds(where: { buyer: $buyer }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      productData
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PRODUCT_PURCHASES_BY_CREATOR = gql`
  query GetProductPurchasesByCreator($creator: String!) {
    productPurchaseds(where: { creator: $creator }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      productData
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

export const GET_PRODUCT_PURCHASES_BY_TOKEN = gql`
  query GetProductPurchasesByToken($token: String!) {
    productPurchaseds(where: { token: $token }, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      productData
      timestampParam
      block_number
      timestamp_
      transactionHash_
      contractId_
    }
  }
`;

// ========================================
// COMPREHENSIVE DASHBOARD QUERIES
// ========================================

export const GET_COMPLETE_CREATOR_ACTIVITY = gql`
  query GetCompleteCreatorActivity($creator: String!, $first: Int!) {
    payments: paymentProcesseds(
      where: { creator: $creator },
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      linkId
      payer
      linkType
      amount
      token
      timestamp_
      transactionHash_
    }
    
    donations: donationProcesseds(
      where: { creator: $creator },
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      linkId
      donor
      amount
      platformFee
      token
      message
      timestamp_
      transactionHash_
    }
    
    contentSales: contentPurchaseds(
      where: { creator: $creator },
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      linkId
      buyer
      amount
      token
      contentHash
      timestamp_
      transactionHash_
    }
    
    productSales: productPurchaseds(
      where: { creator: $creator },
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      linkId
      buyer
      amount
      token
      productData
      timestamp_
      transactionHash_
    }
  }
`;

export const GET_COMPLETE_BUYER_ACTIVITY = gql`
  query GetCompleteBuyerActivity($user: String!, $first: Int!) {
    paymentsMade: paymentProcesseds(
      where: { payer: $user },
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      linkId
      creator
      linkType
      amount
      token
      timestamp_
      transactionHash_
    }
    
    donationsMade: donationProcesseds(
      where: { donor: $user },
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      linkId
      creator
      amount
      platformFee
      token
      message
      timestamp_
      transactionHash_
    }
    
    contentPurchases: contentPurchaseds(
      where: { buyer: $user },
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      linkId
      creator
      amount
      token
      contentHash
      timestamp_
      transactionHash_
    }
    
    productPurchases: productPurchaseds(
      where: { buyer: $user },
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      linkId
      creator
      amount
      token
      productData
      timestamp_
      transactionHash_
    }
  }
`;

// ========================================
// ANALYTICS QUERIES
// ========================================

export const GET_PLATFORM_TRANSACTION_STATS = gql`
  query GetPlatformTransactionStats($first: Int!) {
    recentPayments: paymentProcesseds(
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      linkType
      amount
      token
      timestamp_
    }
    
    recentDonations: donationProcesseds(
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      amount
      platformFee
      token
      timestamp_
    }
    
    recentContentSales: contentPurchaseds(
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      amount
      token
      timestamp_
    }
    
    recentProductSales: productPurchaseds(
      orderBy: timestamp_,
      orderDirection: desc,
      first: $first
    ) {
      id
      amount
      token
      timestamp_
    }
  }
`;

export const GET_TOP_CREATORS_BY_VOLUME = gql`
  query GetTopCreatorsByVolume($first: Int!) {
    topPaymentCreators: paymentProcesseds(
      orderBy: amount,
      orderDirection: desc,
      first: $first
    ) {
      creator
      amount
      token
      timestamp_
    }
    
    topDonationCreators: donationProcesseds(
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

export const GET_LINK_PERFORMANCE = gql`
  query GetLinkPerformance($linkId: String!) {
    linkPayments: paymentProcesseds(where: { linkId: $linkId }) {
      id
      payer
      amount
      token
      timestamp_
    }
    
    linkDonations: donationProcesseds(where: { linkId: $linkId }) {
      id
      donor
      amount
      message
      timestamp_
    }
    
    linkContentPurchases: contentPurchaseds(where: { linkId: $linkId }) {
      id
      buyer
      amount
      timestamp_
    }
    
    linkProductPurchases: productPurchaseds(where: { linkId: $linkId }) {
      id
      buyer
      amount
      timestamp_
    }
  }
`;

// ========================================
// TIME-BASED ANALYTICS QUERIES
// ========================================

export const GET_TRANSACTIONS_IN_TIME_RANGE = gql`
  query GetTransactionsInTimeRange($startTime: BigInt!, $endTime: BigInt!, $first: Int!) {
    paymentsInRange: paymentProcesseds(
      where: {
        timestamp__gte: $startTime,
        timestamp__lte: $endTime
      },
      orderBy: timestamp_,
      orderDirection: asc,
      first: $first
    ) {
      id
      linkId
      creator
      payer
      amount
      token
      timestamp_
    }
    
    donationsInRange: donationProcesseds(
      where: {
        timestamp__gte: $startTime,
        timestamp__lte: $endTime
      },
      orderBy: timestamp_,
      orderDirection: asc,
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
    
    contentSalesInRange: contentPurchaseds(
      where: {
        timestamp__gte: $startTime,
        timestamp__lte: $endTime
      },
      orderBy: timestamp_,
      orderDirection: asc,
      first: $first
    ) {
      id
      linkId
      creator
      buyer
      amount
      token
      timestamp_
    }
    
    productSalesInRange: productPurchaseds(
      where: {
        timestamp__gte: $startTime,
        timestamp__lte: $endTime
      },
      orderBy: timestamp_,
      orderDirection: asc,
      first: $first
    ) {
      id
      linkId
      creator
      buyer
      amount
      token
      timestamp_
    }
  }
`;

// ========================================
// REAL-TIME SUBSCRIPTION QUERIES
// ========================================

export const SUBSCRIBE_TO_NEW_PAYMENTS = gql`
  subscription OnNewPayments {
    paymentProcesseds(orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      payer
      creator
      linkType
      amount
      token
      timestamp_
    }
  }
`;

export const SUBSCRIBE_TO_NEW_DONATIONS = gql`
  subscription OnNewDonations {
    donationProcesseds(orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      donor
      creator
      amount
      message
      token
      timestamp_
    }
  }
`;

export const SUBSCRIBE_TO_NEW_CONTENT_PURCHASES = gql`
  subscription OnNewContentPurchases {
    contentPurchaseds(orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      timestamp_
    }
  }
`;

export const SUBSCRIBE_TO_NEW_PRODUCT_PURCHASES = gql`
  subscription OnNewProductPurchases {
    productPurchaseds(orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      buyer
      creator
      amount
      token
      timestamp_
    }
  }
`;

// ========================================
// SIMPLE TEST QUERIES
// ========================================

export const TEST_LATEST_PAYMENTS = gql`
  query TestLatestPayments {
    paymentProcesseds(first: 5, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      creator
      amount
      timestamp_
    }
  }
`;

export const TEST_LATEST_DONATIONS = gql`
  query TestLatestDonations {
    donationProcesseds(first: 5, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      creator
      amount
      timestamp_
    }
  }
`;

export const TEST_LATEST_CONTENT_PURCHASES = gql`
  query TestLatestContentPurchases {
    contentPurchaseds(first: 5, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      creator
      amount
      timestamp_
    }
  }
`;

export const TEST_LATEST_PRODUCT_PURCHASES = gql`
  query TestLatestProductPurchases {
    productPurchaseds(first: 5, orderBy: timestamp_, orderDirection: desc) {
      id
      linkId
      creator
      amount
      timestamp_
    }
  }
`;

// ========================================
// UTILITY FUNCTIONS AND VARIABLE TYPES
// ========================================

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
  creator?: string;
  payer?: string;
  donor?: string;
  buyer?: string;
  user?: string;
}

export interface LinkVariables {
  linkId: string;
}

export interface TokenVariables {
  token: string;
}

export interface LinkTypeVariables {
  linkType: LinkType;
}

// Example usage variables
export const exampleVariables = {
  pagination: {
    first: 10,
    skip: 0
  } as PaginationVariables,
  
  userQuery: {
    creator: "0x1234567890123456789012345678901234567890",
    payer: "0x1234567890123456789012345678901234567890",
    user: "0x1234567890123456789012345678901234567890"
  } as UserVariables,
  
  linkQuery: {
    linkId: "pembayaran-sepatu-123"
  } as LinkVariables,
  
  timeRange: {
    startTime: "1640995200", // Unix timestamp
    endTime: "1641081600",   // Unix timestamp
    first: 100
  } as TimeRangeVariables,
  
  tokenQuery: {
    token: "0xA0b86a33E6441B8Ff8c9d1e28A50B5E9D9B3b2E2"
  } as TokenVariables,
  
  linkTypeQuery: {
    linkType: LinkType.DONATION
  } as LinkTypeVariables
};

// ========================================
// ENDPOINT CONFIGURATION
// ========================================

export const PROCESSOR_GRAPHQL_ENDPOINT = "https://api.goldsky.com/api/public/project_cm65wvklocpxs01yrgj0l4mag/subgraphs/relynk-processor/1.0.0/gn";

export const QUERY_HEADERS = {
  'Content-Type': 'application/json',
  'Accept': 'application/json'
};

// ========================================
// HELPER FUNCTIONS
// ========================================

export function getLinkTypeName(linkType: number): string {
  switch (linkType) {
    case LinkType.PAYMENT:
      return 'Payment';
    case LinkType.DONATION:
      return 'Donation';
    case LinkType.PRODUCT:
      return 'Product';
    case LinkType.CONTENT:
      return 'Content';
    default:
      return 'Unknown';
  }
}

export function formatLinkId(linkId: string): string {
  return linkId.replace(/-/g, ' ').replace(/\b\w/g, l => l.toUpperCase());
}

export function formatTokenAmount(amount: string, decimals: number = 18): string {
  const value = BigInt(amount) / BigInt(10 ** decimals);
  return value.toString();
}

export function formatTimestamp(timestamp: string): string {
  return new Date(parseInt(timestamp) * 1000).toLocaleString();
}
