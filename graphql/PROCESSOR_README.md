# Relynk Processor GraphQL Queries

Complete GraphQL queries for the Relynk Processor on Goldsky.

## Endpoint
```
https://api.goldsky.com/api/public/project_cm65wvklocpxs01yrgj0l4mag/subgraphs/relynk-processor/1.0.0/gn
```

## Files

- **`processor-queries.graphql`** - Complete GraphQL queries in `.graphql` format
- **`complete-processor-queries.ts`** - TypeScript definitions and all queries
- **`processor-query-examples.ts`** - Usage examples and helper functions

## Quick Start

### 1. Using GraphQL directly

```graphql
# Test query to get latest 5 payments
query TestLatestPayments {
  paymentProcesseds(first: 5, orderBy: timestamp_, orderDirection: desc) {
    id
    linkId
    creator
    payer
    amount
    linkType
    timestamp_
  }
}
```

### 2. Using TypeScript/JavaScript

```typescript
import { GraphQLClient } from 'graphql-request';
import { GET_ALL_PAYMENT_PROCESSED, PROCESSOR_GRAPHQL_ENDPOINT } from './complete-processor-queries';

const client = new GraphQLClient(PROCESSOR_GRAPHQL_ENDPOINT);

// Get all payments with pagination
async function getAllPayments() {
  const response = await client.request(GET_ALL_PAYMENT_PROCESSED, {
    first: 10,
    skip: 0
  });
  return response.paymentProcesseds;
}
```

### 3. Using curl

```bash
curl -X POST \
  https://api.goldsky.com/api/public/project_cm65wvklocpxs01yrgj0l4mag/subgraphs/relynk-processor/1.0.0/gn \
  -H "Content-Type: application/json" \
  -d '{
    "query": "{ paymentProcesseds(first: 5, orderBy: timestamp_, orderDirection: desc) { id linkId creator amount timestamp_ } }"
  }'
```

## Available Queries

### Payment Processing
- `GET_ALL_PAYMENT_PROCESSED` - Get all payment events with pagination
- `GET_PAYMENTS_BY_LINK_ID` - Get payments for specific link
- `GET_PAYMENTS_BY_PAYER` - Get payments by payer address
- `GET_PAYMENTS_BY_CREATOR` - Get payments by creator address
- `GET_PAYMENTS_BY_LINK_TYPE` - Get payments by link type
- `GET_PAYMENTS_BY_TOKEN` - Get payments by token address

### Donation Processing
- `GET_ALL_DONATION_PROCESSED` - Get all donation events
- `GET_DONATIONS_BY_LINK_ID` - Get donations for specific link
- `GET_DONATIONS_BY_DONOR` - Get donations by donor address
- `GET_DONATIONS_BY_CREATOR` - Get donations by creator address
- `GET_DONATIONS_BY_TOKEN` - Get donations by token address

### Content Purchases
- `GET_ALL_CONTENT_PURCHASED` - Get all content purchase events
- `GET_CONTENT_PURCHASES_BY_LINK_ID` - Get content purchases for specific link
- `GET_CONTENT_PURCHASES_BY_BUYER` - Get content purchases by buyer
- `GET_CONTENT_PURCHASES_BY_CREATOR` - Get content purchases by creator
- `GET_CONTENT_PURCHASES_BY_TOKEN` - Get content purchases by token

### Product Purchases
- `GET_ALL_PRODUCT_PURCHASED` - Get all product purchase events
- `GET_PRODUCT_PURCHASES_BY_LINK_ID` - Get product purchases for specific link
- `GET_PRODUCT_PURCHASES_BY_BUYER` - Get product purchases by buyer
- `GET_PRODUCT_PURCHASES_BY_CREATOR` - Get product purchases by creator
- `GET_PRODUCT_PURCHASES_BY_TOKEN` - Get product purchases by token

### Comprehensive Dashboards
- `GET_COMPLETE_CREATOR_ACTIVITY` - All creator activity in one query
- `GET_COMPLETE_BUYER_ACTIVITY` - All buyer activity in one query

### Analytics & Performance
- `GET_PLATFORM_TRANSACTION_STATS` - Platform transaction statistics
- `GET_TOP_CREATORS_BY_VOLUME` - Top creators by transaction volume
- `GET_LINK_PERFORMANCE` - Performance analytics for specific links
- `GET_TRANSACTIONS_IN_TIME_RANGE` - Time-based transaction analytics

## Link Types

The Relynk Processor supports 4 types of links:

```typescript
enum LinkType {
  PAYMENT = 0,   // General payments
  DONATION = 1,  // Donations with messages
  PRODUCT = 2,   // Product purchases
  CONTENT = 3    // Content purchases
}
```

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
  "creator": "0x1234567890123456789012345678901234567890",
  "payer": "0x1234567890123456789012345678901234567890",
  "donor": "0x1234567890123456789012345678901234567890",
  "buyer": "0x1234567890123456789012345678901234567890"
}

// Link queries
{ "linkId": "pembayaran-sepatu-123" }

// Link type queries
{ "linkType": 1 } // 0=Payment, 1=Donation, 2=Product, 3=Content

// Token queries
{ "token": "0xA0b86a33E6441B8Ff8c9d1e28A50B5E9D9B3b2E2" }

// Time range (Unix timestamps)
{ 
  "startTime": "1640995200",
  "endTime": "1641081600"
}
```

## Events Schema

The subgraph indexes these RelynkProcessor events:

- **PaymentProcessed** - When a general payment is processed
- **DonationProcessed** - When a donation is processed (includes message)
- **ContentPurchased** - When content is purchased
- **ProductPurchased** - When a product is purchased

## Common Query Patterns

### Get Complete Creator Dashboard
```graphql
query GetCreatorDashboard($creator: String!, $first: Int!) {
  payments: paymentProcesseds(where: { creator: $creator }, first: $first, orderBy: timestamp_, orderDirection: desc) {
    id linkId payer amount token timestamp_
  }
  donations: donationProcesseds(where: { creator: $creator }, first: $first, orderBy: timestamp_, orderDirection: desc) {
    id linkId donor amount message token timestamp_
  }
  contentSales: contentPurchaseds(where: { creator: $creator }, first: $first, orderBy: timestamp_, orderDirection: desc) {
    id linkId buyer amount token timestamp_
  }
  productSales: productPurchaseds(where: { creator: $creator }, first: $first, orderBy: timestamp_, orderDirection: desc) {
    id linkId buyer amount token timestamp_
  }
}
```

### Get Link Performance Analytics
```graphql
query GetLinkAnalytics($linkId: String!) {
  payments: paymentProcesseds(where: { linkId: $linkId }) {
    id payer amount timestamp_
  }
  donations: donationProcesseds(where: { linkId: $linkId }) {
    id donor amount message timestamp_
  }
  contentPurchases: contentPurchaseds(where: { linkId: $linkId }) {
    id buyer amount timestamp_
  }
  productPurchases: productPurchaseds(where: { linkId: $linkId }) {
    id buyer amount timestamp_
  }
}
```

### Get Donations with Messages
```graphql
query GetDonationsWithMessages($creator: String!) {
  donationProcesseds(
    where: { creator: $creator }
    orderBy: timestamp_
    orderDirection: desc
  ) {
    id
    linkId
    donor
    amount
    message
    token
    timestamp_
  }
}
```

### Get Recent Activity by Type
```graphql
query GetRecentActivityByType($linkType: Int!, $timeThreshold: BigInt!) {
  paymentProcesseds(
    where: { 
      linkType: $linkType,
      timestamp__gte: $timeThreshold 
    }
    orderBy: timestamp_
    orderDirection: desc
  ) {
    id
    linkId
    creator
    payer
    amount
    timestamp_
  }
}
```

### Get Platform Revenue Analytics
```graphql
query GetPlatformRevenue($startTime: BigInt!, $endTime: BigInt!) {
  payments: paymentProcesseds(
    where: { 
      timestamp__gte: $startTime,
      timestamp__lte: $endTime 
    }
  ) {
    amount token
  }
  donations: donationProcesseds(
    where: { 
      timestamp__gte: $startTime,
      timestamp__lte: $endTime 
    }
  ) {
    amount platformFee token
  }
}
```

## Real-time Subscriptions

Monitor live activity with subscriptions:

```graphql
# Monitor new payments
subscription OnNewPayments {
  paymentProcesseds(orderBy: timestamp_, orderDirection: desc) {
    id linkId creator payer amount timestamp_
  }
}

# Monitor new donations with messages
subscription OnNewDonations {
  donationProcesseds(orderBy: timestamp_, orderDirection: desc) {
    id linkId creator donor amount message timestamp_
  }
}
```

## Helper Functions

The TypeScript files include useful helper functions:

```typescript
// Format link types
getLinkTypeName(0) // Returns "Payment"
getLinkTypeName(1) // Returns "Donation"

// Format link IDs
formatLinkId("pembayaran-sepatu-123") // Returns "Pembayaran Sepatu 123"

// Format token amounts
formatTokenAmount("1000000000000000000", 18) // Returns "1"

// Calculate creator volumes
calculateCreatorVolume(creatorActivity) // Returns volume breakdown

// Get transaction summaries
getTransactionSummary(activity) // Returns transaction counts
```

## Analytics Use Cases

1. **Creator Dashboard**: Show earnings, transaction history, popular links
2. **Platform Analytics**: Track total volume, popular content, user engagement  
3. **Link Performance**: Monitor click-through rates, conversion rates, revenue per link
4. **User Behavior**: Track buyer patterns, donation frequency, content preferences
5. **Financial Reporting**: Calculate platform fees, creator earnings, token distributions

## Support

For questions about the Relynk project or these queries, please check the main project documentation.
