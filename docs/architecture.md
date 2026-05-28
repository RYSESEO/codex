# CodexLearn Architecture

## Overview

CodexLearn is a SwiftUI iOS application built with MVVM architecture, SwiftData for persistence, and StoreKit 2 for subscriptions.

## Data Flow

```
User Action → View → ViewModel → Service → (API / SwiftData) → ViewModel → View Update
```

## Core Components

### 1. AI Agent Service

The heart of the app. When a user submits a topic:

1. Service builds an expert system prompt that positions the AI as a domain specialist
2. Sends a structured generation request for all three difficulty paths
3. Parses the JSON response into `GeneratedContent`
4. `TopicService` populates the SwiftData models from the generated content
5. Paths are created with appropriate lock states based on subscription tier

### 2. Subscription & Access Control

```
Free Tier:
├── 1 active topic
├── Beginner path: always unlocked
├── Intermediate/Expert: 1 credit per day
└── Credits reset at midnight (local time)

Paid Tiers (Pro/Premium):
├── 3 concurrent topics
├── All paths unlocked
└── No credit system
```

Access checks happen at two levels:
- **TopicService**: Prevents creating topics beyond the limit
- **SubscriptionService**: Controls path access and credit consumption

### 3. Progress & Certificate System

Progress is tracked per-lesson with `ProgressRecord` entries:
- Each completed lesson creates a record with time spent and optional quiz score
- Records are linked to user, topic, path difficulty, and lesson
- Duplicate completion is prevented at the service level

Certificate issuance flow:
1. User completes a lesson → `ProgressService.completeLesson()`
2. Service checks if the entire path is now complete
3. If path complete, checks if all 3 paths for the topic are done
4. If topic fully complete → issues a `Certificate` and marks topic as `.completed`
5. Certificate includes completion dates for each path, total hours, and lesson count

### 4. Data Models (SwiftData)

```
User
├── topics: [Topic]
├── certificates: [Certificate]
└── progressRecords: [ProgressRecord]

Topic
└── learningPaths: [LearningPath]

LearningPath
└── lessons: [Lesson]

Lesson
└── quizQuestions: [QuizQuestion]
```

All relationships use `.cascade` delete rules for data integrity.

### 5. Authentication

Two auth methods:
- **Sign In with Apple** — Primary method using `AuthenticationServices`
- **Email/Password** — Fallback with keychain token storage

Session restoration happens on app launch via stored keychain token.

## View Hierarchy

```
CodexLearnApp
└── ContentView
    ├── OnboardingView (first launch)
    ├── LoginView (unauthenticated)
    └── MainTabView (authenticated)
        ├── HomeView → TopicDetailView → LearningPathView → LessonView
        ├── CertificateListView → CertificateDetailView
        ├── SubscriptionView
        └── ProfileView
```

## Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `AI_API_ENDPOINT` | AI API URL | `https://api.openai.com/v1/chat/completions` |
| `AI_API_KEY` | API authentication key | (none) |

### StoreKit Product IDs

| Product ID | Description |
|-----------|-------------|
| `com.codexlearn.pro.monthly` | Pro monthly subscription |
| `com.codexlearn.premium.monthly` | Premium monthly subscription |
| `com.codexlearn.pro.yearly` | Pro yearly subscription |
| `com.codexlearn.premium.yearly` | Premium yearly subscription |
