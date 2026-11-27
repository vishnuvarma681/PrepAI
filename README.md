# PrepAI

PrepAI is an AI-powered placement preparation application designed to help students improve their resumes, identify skill gaps, optimize resume bullet points, and practice for job interviews. The application provides resume analysis, ATS scoring, skill-gap analysis, resume improvement, and AI-powered mock interviews with detailed performance reports.

**PrepAI Demo Video:** 
[Watch the Demo](https://drive.google.com/file/d/1-uocJHkuxTVhcbMafsObAbnVFif-mltV/view?usp=drive_link)

## Features

- **User Authentication:** Register and sign in to access personalized placement preparation tools.
- **Resume Upload:** Upload and manage resumes for analysis and optimization.
- **ATS Scoring:** Analyze resumes and evaluate their compatibility with job requirements.
- **Matched Skills Analysis:** Identify skills that match the selected job role or requirements.
- **Missing Skills Analysis:** Identify skills that need improvement based on job requirements.
- **Skill Gap Analysis:** Analyze skill gaps and provide a personalized learning roadmap.
- **Resume Improvement:** Receive AI-generated suggestions to improve resume sections, including professional summary, education, technical skills, projects, and wording.
- **Bullet Point Optimizer:** Transform resume bullet points into professional, action-oriented, and impactful statements.
- **AI Mock Interviews:** Practice interviews by selecting topics, difficulty levels, and interview duration.
- **Interview Performance Reports:** Receive detailed feedback, technical scores, communication feedback, strengths, and areas for improvement.
- **Interview History:** Access previous interview sessions and performance reports.
- **Profile Management:** Manage personal profile information.

## Tech Stack

| Layer | Technologies |
|---|---|
| Mobile Application | Flutter, Dart |
| Authentication | User Authentication |
| AI Integration | Microsoft Azure AI, Microsoft Foundry |
| Backend Integration | Azure Functions |
| Backend Runtime | Python |
| Resume Analysis | AI-powered ATS analysis |
| Resume Optimization | AI-powered resume and bullet point optimization |
| Interview System | AI-powered mock interview |
| Development Tools | Flutter CLI, Python, Azure Functions Core Tools, Azure CLI |

## Application Workflow

1. The user registers or signs in to PrepAI.
2. The user accesses the application dashboard.
3. The user uploads a resume for analysis.
4. The application analyzes the resume and generates an ATS score.
5. The user reviews matched skills, missing skills, and keyword analysis.
6. The user accesses skill-gap analysis to understand required skills and receive a learning roadmap.
7. The user uses resume improvement tools to enhance different sections of the resume.
8. The user enters resume bullet points and receives optimized versions.
9. The user starts an AI mock interview by selecting topics, difficulty, and duration.
10. The user completes the interview and receives an AI-generated performance report.
11. The user revisits previous interview sessions through interview history.

## Getting Started

Follow these steps to set up the project locally.

### Prerequisites

Install the following tools:

- Flutter SDK
- Dart SDK compatible with the version in `pubspec.yaml`
- Android Studio
- Python
- Azure Functions Core Tools v4
- Azure CLI
- Microsoft Azure account
- Microsoft Foundry project with the required AI agents configured

Verify your installations:

```bash
flutter --version
dart --version
python --version
az --version
func --version
```

### 1. Clone the Repository

```bash
git clone https://github.com/vishnuvarma681/prepai.git
cd prepai
```

The commands below assume the repository contains the `Frontend/` and `azure_functions/` folders at its root.

### 2. Configure the Flutter Application

Navigate to the Flutter project directory:

```bash
cd Frontend
```

Install the required dependencies:

```bash
flutter pub get
```

Ensure that the application configuration and required API endpoints are configured correctly.

### 3. Configure Azure Functions

Navigate to the Azure Functions project directory:

```bash
cd azure_functions
```

Create and activate a Python virtual environment if required.

Install the required dependencies:

```bash
pip install -r requirements.txt
```

Configure the required environment variables and AI agent connection settings for the local environment.

### 4. Configure Microsoft Foundry

PrepAI integrates with Microsoft Foundry for AI-powered resume analysis, optimization, and interview-related functionality.

1. Open Microsoft Foundry in the Azure portal.
2. Open the configured Foundry project.
3. Configure the required AI agents.
4. Configure the model and agent instructions.
5. Ensure Azure Functions has the correct AI agent connection settings.
6. Verify the connection between Azure Functions and the Foundry agents.

Keep API credentials, connection strings, and other secrets out of GitHub.

### 5. Run Azure Functions Locally

Open a terminal in the Azure Functions project directory:

```bash
func start
```

Keep the Azure Functions terminal running while testing the Flutter application.

### 6. Run the Flutter Application

Open another terminal in the Flutter project directory:

```bash
cd Frontend
flutter run
```

Select an Android emulator or connected Android device when prompted.

## Application Modules

### 1. ATS Score

The ATS Score module analyzes uploaded resumes and evaluates their compatibility with job requirements.

It provides:

- ATS compatibility score.
- Keyword analysis.
- Matched skills.
- Missing skills.
- Resume strength indicators.

### 2. Skill Gap Analysis

The Skill Gap Analysis module evaluates the skills required for a selected role and helps users identify areas that need improvement.

It provides:

- Required skill analysis.
- Identified skill gaps.
- Skill improvement recommendations.
- Personalized learning roadmap.

### 3. Resume Improvement

The Resume Improvement module provides AI-powered recommendations to improve the quality, structure, and presentation of a resume.

Users can improve sections such as:

- Professional summary.
- Education.
- Technical skills.
- Projects.
- Resume wording and formatting.

### 4. Bullet Point Optimizer

The Bullet Point Optimizer helps users improve the descriptions of their experiences and projects.

It transforms basic resume bullet points into professional, action-oriented, and impactful statements to better communicate accomplishments and technical contributions.

### 5. AI Mock Interview

The AI Mock Interview module allows students to practice interview scenarios based on their preparation needs.

Users can:

- Select interview topics.
- Choose difficulty levels.
- Configure interview duration.
- Answer interview questions.
- Practice technical interview scenarios.

### 6. Interview Performance Report

After completing a mock interview, users receive a performance report containing feedback about their interview.

The report includes:

- Interview performance scores.
- Technical performance evaluation.
- Communication feedback.
- Strengths.
- Areas for improvement.
- Interview feedback and recommendations.

### 7. Interview History

The Interview History module allows users to access previously completed mock interviews and review their performance reports to track their preparation progress.

### 8. Profile Management

The Profile Management module allows users to manage their personal profile information within the application.

## Security Notes

- Never commit API keys, secrets, credentials, or environment configuration containing sensitive information.
- Keep Azure credentials and AI connection settings securely configured.
- Do not expose sensitive Azure configuration in the Flutter application.
- Use secure configuration and authentication practices when deploying the application.
- Local development configuration should not be used as a production configuration.

---

**Developed by Vishnu Varma.**
