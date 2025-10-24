# RecipeVault 

A decentralized culinary innovation platform that connects chefs with food enthusiasts through blockchain-based funding and taste-testing milestones.

## Overview

RecipeVault enables innovative chefs to propose ambitious culinary projects and receive funding from a community of foodies. Projects are divided into courses, with budget releases tied to successful taste-test milestones approved by the head chef.

## Key Features

- **Decentralized Recipe Proposals**: Chefs can submit culinary concepts with detailed visions and multi-course structures
- **Foodie-Backed Funding**: Community members back recipes with STX tokens, voting on their approval
- **Milestone-Based Releases**: Funds are released per course after taste-testing and approval
- **Consensus Mechanism**: 55% foodie approval required for recipe commissioning
- **Transparent Tracking**: All courses, budgets, and taste notes recorded on-chain

## Core Concepts

### Culinary Recipes
Each recipe proposal includes:
- Dish name and culinary vision
- Total budget allocation
- Multiple courses (1-5 per recipe)
- Tasting period (~7 days)

### Recipe Courses
Individual stages of recipe development:
- Ingredient budgets
- Course descriptions
- Taste notes documentation
- Status tracking (Preparing → Review Pending → Served)

### Foodie Backing
Community funding mechanism:
- Minimum 200 STX contribution
- Approve or reject votes
- Weighted influence based on contribution

## Smart Contract Functions

### For Chefs

**propose-culinary-recipe**
```clarity
(propose-culinary-recipe 
    "Molecular Gastronomy Tasting Menu" 
    "A 5-course journey through innovative cooking techniques..." 
    u5000000 
    u5)
```

**design-recipe-course**
```clarity
(design-recipe-course recipe-id u0 u1000000 "Spherified olive oil pearls with...")
```

**submit-taste-notes**
```clarity
(submit-taste-notes recipe-id course-id "Successfully executed with...")
```

### For Foodies

**provide-foodie-backing**
```clarity
(provide-foodie-backing recipe-id true u500)
```

### For Head Chef (Admin)

**approve-course-completion**
```clarity
(approve-course-completion recipe-id course-id)
```

## Read-Only Functions

- `get-culinary-recipe` - Retrieve recipe details
- `get-recipe-course` - View course information
- `get-foodie-backing` - Check backing status
- `get-recipe-verdict` - Determine recipe approval status
- `get-recipe-counter` - Total recipes proposed
- `get-foodie-portfolio` - View foodie's investment history

## Recipe Status Flow

```
TASTING → (consensus reached) → APPROVED/DECLINED
   ↓
PREPARING → REVIEW_PENDING → SERVED
   ↓
COMPLETED (all courses served)
```

## Constants & Limits

- **Minimum Backing**: 200 STX
- **Tasting Period**: 672 blocks (~7 days)
- **Approval Threshold**: 55%
- **Max Budget**: 600,000,000 microSTX
- **Course Limit**: 1-5 per recipe
- **Min Dish Name**: 8 characters
- **Min Description**: 20 characters

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u400 | ERR_HEAD_CHEF_ONLY | Action restricted to head chef |
| u401 | ERR_INVALID_RECIPE | Recipe ID doesn't exist |
| u402 | ERR_DUPLICATE_BACKING | Already backed this recipe |
| u403 | ERR_INSUFFICIENT_CONTRIBUTION | Below minimum backing amount |
| u404 | ERR_TASTING_CLOSED | Tasting period ended |
| u405 | ERR_COURSE_INVALID | Invalid course configuration |
| u406 | ERR_RECIPE_NOT_APPROVED | Recipe needs approval |
| u407 | ERR_INVALID_BUDGET | Budget outside valid range |
| u408 | ERR_INVALID_COURSE_COUNT | Invalid number of courses |
| u409 | ERR_INVALID_DISH_NAME | Dish name too short |
| u410 | ERR_INVALID_DESCRIPTION | Description too short |

## Use Cases

1. **Experimental Cuisine**: Fund avant-garde culinary experiments
2. **Regional Specialties**: Preserve and innovate traditional recipes
3. **Sustainable Cooking**: Support eco-friendly culinary initiatives
4. **Culinary Education**: Crowdfund cooking technique documentation
5. **Pop-Up Restaurants**: Finance temporary dining experiences

## Security Features

- Single backing per foodie per recipe
- Time-locked tasting periods
- Milestone-based fund releases
- Immutable on-chain records
- Weighted voting prevents manipulation

## Future Enhancements

- NFT recipe ownership
- Reputation system for chefs
- Secondary market for recipe rights
- Multi-sig for high-value recipes
- Cross-chain integration

