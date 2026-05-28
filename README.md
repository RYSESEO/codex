# CodexLearn — The Ultimate Learning App

AI-powered iOS learning app that generates personalized beginner, intermediate, and expert learning paths for any topic.

## How It Works

1. **Submit a Topic** — Enter any subject you want to learn
2. **AI Expert Generation** — The AI agent becomes an expert in your topic and designs structured curricula across three difficulty levels
3. **Learn & Progress** — Work through lessons, take quizzes, and track your mastery
4. **Earn Certificates** — Complete all three paths to earn a digital certificate

## Features

- **AI-Generated Learning Paths** — Beginner, Intermediate, Expert curricula for any topic
- **Freemium Model** — Free users get 1 topic with beginner path + 1 daily credit for intermediate/expert
- **Paid Plans** — Pro ($9.99/mo) and Premium ($19.99/mo) unlock all paths and 3 concurrent topics
- **Digital Certificates** — Shareable certificates upon completing all paths for a topic
- **Progress Tracking** — Never repeat lessons; progress is saved across sessions
- **Quiz System** — Knowledge checks with explanations at key checkpoints
- **Sign In with Apple** — Seamless authentication
- **StoreKit 2** — Modern in-app subscription management

## Tech Stack

| Layer | Technology |
|-------|-----------|
| UI | SwiftUI (iOS 17+) |
| Persistence | SwiftData |
| Architecture | MVVM with `@Observable` |
| Auth | Sign In with Apple + Keychain |
| Payments | StoreKit 2 |
| AI | OpenAI-compatible API (configurable) |
| Testing | Swift Testing + XCTest |

## Project Structure

```
CodexLearn/
├── App/                    # App entry point & root views
│   ├── CodexLearnApp.swift
│   └── ContentView.swift
├── Models/                 # SwiftData models
│   ├── User.swift
│   ├── Topic.swift
│   ├── LearningPath.swift
│   ├── Lesson.swift
│   ├── QuizQuestion.swift
│   ├── Certificate.swift
│   ├── Subscription.swift
│   └── ProgressRecord.swift
├── ViewModels/             # Business logic & state management
│   ├── AuthViewModel.swift
│   ├── TopicViewModel.swift
│   ├── LearningPathViewModel.swift
│   ├── SubscriptionViewModel.swift
│   └── CertificateViewModel.swift
├── Views/                  # SwiftUI views organized by feature
│   ├── Onboarding/
│   ├── Auth/
│   ├── Home/
│   ├── Topic/
│   ├── Learning/
│   ├── Certificate/
│   ├── Subscription/
│   ├── Profile/
│   └── Components/         # Reusable UI components
├── Services/               # Core business services
│   ├── AIAgentService.swift
│   ├── AuthService.swift
│   ├── TopicService.swift
│   ├── SubscriptionService.swift
│   ├── ProgressService.swift
│   └── CertificateService.swift
├── Navigation/             # Tab & navigation infrastructure
├── Utilities/              # Constants, extensions, helpers
└── Resources/              # Assets, Info.plist
CodexLearnTests/            # Unit tests
CodexLearnUITests/          # UI tests
docs/                       # Architecture documentation
```

## Subscription Tiers

| Feature | Free | Pro ($9.99/mo) | Premium ($19.99/mo) |
|---------|------|----------------|---------------------|
| Active topics | 1 | 3 | 3 |
| Beginner path | Always unlocked | All unlocked | All unlocked |
| Intermediate/Expert | 1 credit/day | Unlimited | Unlimited |
| Certificates | — | Digital | Digital + sharing |
| AI generation | Standard | Standard | Priority |
| Offline access | — | — | Included |

## Getting Started

### Prerequisites

- Xcode 15.0+
- iOS 17.0+ deployment target
- Apple Developer account (for StoreKit testing & Sign In with Apple)

### Setup

1. Clone the repo:
   ```bash
   git clone https://github.com/RYSESEO/codex.git
   ```

2. Open in Xcode:
   - Create a new Xcode project (iOS App, SwiftUI, SwiftData)
   - Replace the generated source files with the `CodexLearn/` directory contents
   - Add `CodexLearnTests/` and `CodexLearnUITests/` as test targets

3. Configure the AI API:
   - Set `AI_API_ENDPOINT` and `AI_API_KEY` environment variables in your Xcode scheme
   - Default endpoint: OpenAI Chat Completions API

4. Configure StoreKit:
   - Create a StoreKit configuration file for testing subscriptions locally
   - Product IDs: `com.codexlearn.pro.monthly`, `com.codexlearn.premium.monthly`

5. Build and run on simulator or device

## Architecture

The app follows **MVVM** with clear separation of concerns:

- **Models** — SwiftData `@Model` classes define the data layer
- **Services** — Singleton services handle business logic (AI generation, auth, payments, progress)
- **ViewModels** — `@Observable` classes bridge services and views
- **Views** — Pure SwiftUI views driven by view model state

See [docs/architecture.md](docs/architecture.md) for detailed architecture documentation.

## License

Private — All rights reserved.
