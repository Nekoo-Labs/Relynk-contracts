# Relynk GraphQL Queries

Complete GraphQL queries for both Relynk contracts on Goldsky.

## 📊 Available Subgraphs

### 1. Profile Registry
**Endpoint:** 
```
https://api.goldsky.com/api/public/project_cm65wvklocpxs01yrgj0l4mag/subgraphs/relynk-profile/1.0.0/gn
```

**Files:**
- `profile-queries.graphql` - Complete GraphQL queries
- `complete-profile-queries.ts` - TypeScript definitions and queries
- `profile-query-examples.ts` - Usage examples

### 2. Relynk Processor  
**Endpoint:**
```
https://api.goldsky.com/api/public/project_cm65wvklocpxs01yrgj0l4mag/subgraphs/relynk-processor/1.0.0/gn
```

**Files:**
- `processor-queries.graphql` - Complete GraphQL queries
- `complete-processor-queries.ts` - TypeScript definitions and queries  
- `processor-query-examples.ts` - Usage examples
- `PROCESSOR_README.md` - Detailed processor documentation

## 🚀 Quick Start

### Profile Registry Quick Test
```graphql
query TestLatestProfiles {
  profileCreateds(first: 5, orderBy: timestamp_, orderDirection: desc) {
    id
    username
    owner
    timestamp_
  }
}
```

### Processor Quick Test
```graphql
query TestLatestPayments {
  paymentProcesseds(first: 5, orderBy: timestamp_, orderDirection: desc) {
    id
    linkId
    creator
    amount
    timestamp_
  }
}
```

## 📋 Profile Registry Features

### Profile Management
- Get all profiles with pagination
- Get specific profile by username
- Search profiles by partial username
- Get profiles by owner address

### Profile Updates & History
- Get all profile updates
- Get update history for specific users
- Track profile metadata changes over time

### Earnings & Withdrawals
- Get all earnings withdrawals
- Get creator earnings history
- Get withdrawals by token type
- Track platform fees collected

### Fee Configuration
- Get fee config updates
- Track custom fee settings per profile

### Analytics & Statistics
- Platform statistics and metrics
- Top creators by earnings
- Time-based analytics
- Recent activity feeds

## 💳 Processor Features

### Payment Processing
- Get all payment events with pagination
- Get payments for specific links
- Get payments by payer/creator address
- Filter by link type (Payment/Donation/Product/Content)

### Transaction Types
- **Payments** - General payment processing
- **Donations** - Donations with optional messages
- **Content Purchases** - Digital content sales
- **Product Purchases** - Physical/digital product sales

### Analytics & Performance
- Complete creator activity dashboards
- Complete buyer activity tracking
- Link performance analytics
- Platform transaction statistics
- Top performers by volume
- Time-based transaction analytics

## 🔧 Installation

To use the TypeScript examples:

```bash
npm install graphql-request graphql
```

## 📊 Common Use Cases

### Creator Dashboard
```typescript
// Get complete creator activity
const creatorData = await getCompleteCreatorActivity(creatorAddress, 50);

// Calculate total earnings
const volume = calculateCreatorVolume(creatorData);
console.log(`Total volume: ${formatTokenAmount(volume.totalVolume.toString())}`);
```

### Platform Analytics  
```typescript
// Get platform statistics
const stats = await getPlatformStats(100);

// Get recent activity
const recent = await getRecentTransactions(24); // Last 24 hours
```

### Link Performance
```typescript
// Analyze specific link performance
const performance = await getLinkAnalytics("my-product-link");
const formatted = formatLinkPerformance(performance);

console.log(`Revenue: ${formatTokenAmount(formatted.totalRevenue.toString())}`);
console.log(`Transactions: ${formatted.totalTransactions}`);
console.log(`Unique users: ${formatted.uniqueUsers}`);
```

## 🎯 Example Variables

```typescript
// Pagination
{ "first": 10, "skip": 0 }

// User queries
{ 
  "owner": "0x1234567890123456789012345678901234567890",
  "username": "johndoe",
  "creator": "0x1234567890123456789012345678901234567890",
  "payer": "0x1234567890123456789012345678901234567890"
}

// Link queries
{ "linkId": "pembayaran-sepatu-123" }

// Time range (Unix timestamps)
{ 
  "startTime": "1640995200",
  "endTime": "1641081600"
}

// Token queries
{ "token": "0xA0b86a33E6441B8Ff8c9d1e28A50B5E9D9B3b2E2" }

// Link type queries (for processor)
{ "linkType": 1 } // 0=Payment, 1=Donation, 2=Product, 3=Content
```

## 🔄 Real-time Subscriptions

Both subgraphs support real-time subscriptions:

```graphql
# Profile Registry - New profiles
subscription OnNewProfiles {
  profileCreateds(orderBy: timestamp_, orderDirection: desc) {
    id username owner timestamp_
  }
}

# Processor - New payments
subscription OnNewPayments {
  paymentProcesseds(orderBy: timestamp_, orderDirection: desc) {
    id linkId creator payer amount timestamp_
  }
}
```

## 📄 Documentation

- **Profile Registry**: See the detailed queries in `profile-queries.graphql` and examples in `profile-query-examples.ts`
- **Processor**: See `PROCESSOR_README.md` for comprehensive processor documentation

## 🛠 Schema Overview

### Profile Registry Events
- **ProfileCreated** - New profile registrations
- **ProfileUpdated** - Profile metadata updates  
- **ProfileFeeConfigUpdated** - Fee configuration changes
- **EarningsWithdrawn** - Creator earnings withdrawals
- **PlatformFeeUpdated** - Platform fee changes (admin)
- **OwnershipTransferred** - Contract ownership changes (admin)

### Processor Events  
- **PaymentProcessed** - General payment processing
- **DonationProcessed** - Donation processing with messages
- **ContentPurchased** - Digital content purchases
- **ProductPurchased** - Product purchases

## 🎉 Ready to Use

All queries are production-ready with:
- ✅ Proper TypeScript types
- ✅ Error handling examples
- ✅ Pagination support  
- ✅ Real-time subscriptions
- ✅ Analytics helpers
- ✅ Format utilities

Perfect for building Relynk frontends, dashboards, and analytics tools!
