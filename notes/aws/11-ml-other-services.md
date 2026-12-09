# ML & Other Services: Service Reference

From the cheat sheet's "ML & other services" tab. These are light on SAA and heavier on CLF: usually you only need to match the service name to its one-line job.

## Machine learning (pre-trained unless noted)

| Service | What it does | Exam cue | Gotcha |
|---|---|---|---|
| **Rekognition** | Analyzes images and video: faces, objects, text, celebrities, unsafe content | "Detect faces or objects in images", "content moderation" | Custom Labels for your own object types |
| **Textract** | Extracts text, forms and tables from scanned documents | "Extract data from scanned forms, invoices or receipts" | More than OCR: it understands form fields and tables |
| **Comprehend** | NLP: sentiment, entities, key phrases, language detection | "Sentiment of customer reviews", "find entities in text" | Comprehend Medical extracts medical information |
| **Transcribe** | Speech to text | "Convert call recordings to text", "generate subtitles" | Can identify speakers and redact personal information |
| **Polly** | Text to speech | "Convert text to lifelike speech" | Opposite of Transcribe |
| **Translate** | Language translation | "Translate content into other languages" | Real-time or batch |
| **Lex** | Conversational chatbots with voice and text | "Build a chatbot" | Often paired with Amazon Connect |
| **Kendra** | Intelligent enterprise search with natural-language questions | "Search internal documents with natural-language questions" | Connectors for S3, SharePoint, Salesforce and more |
| **Personalize** | Real-time personalized recommendations | "Product recommendations like Amazon.com" | No ML expertise needed |
| **SageMaker AI** | Build, train and deploy **your own** ML models | "Data scientists build and train custom models" | The custom-model option; the rest here are pre-trained |
| **Bedrock** | Foundation models (generative AI) through an API, with knowledge bases for RAG and agents | "Generative AI", "use a foundation model without managing infrastructure" | Your data isn't used to train the base models |
| **Forecast** | Time-series forecasting (demand, inventory, staffing) from historical data | "Predict future product demand from historical sales" | Closed to new customers since 2024 (SageMaker Canvas is the successor); older questions may still name it |
| **Fraud Detector** | Managed ML to detect online fraud (fake sign-ups, payment fraud) | "Identify potentially fraudulent online activity" | Not GuardDuty (threats to your AWS account) or Macie (sensitive data in S3) |
| **Amazon Q** | Generative AI assistant: Q Business answers from company data; Q Developer helps with code and the console | "Gen AI assistant over internal documents" = Q Business; "AI coding help" = Q Developer | Bedrock = build your own gen AI apps; Q = ready-made assistant |

Pricing is usage-based throughout (per image, page, character, second of audio, request, or token).

## Front-end & mobile

| Service | What it does | Exam cue | Gotcha |
|---|---|---|---|
| **Amplify** | Build and host full-stack web and mobile apps, with auth, APIs and hosting | "Quickly build and host a web or mobile app" | Uses Cognito, AppSync and S3/CloudFront under the hood |
| **AppSync** | Managed GraphQL APIs with real-time subscriptions and offline sync | "GraphQL", "real-time updates to mobile or web clients" | Can pull from DynamoDB, Lambda, RDS and HTTP in one query |
| **Device Farm** | Tests apps on real phones, tablets and browsers | "Test a mobile app on many real devices" | Real devices, not emulators |

## Developer tools

| Service | What it does | Exam cue | Gotcha |
|---|---|---|---|
| **CodeCommit** | Managed Git repositories | "Private Git repository on AWS" (older questions) | No longer available to new customers |
| **CodeBuild** | Compiles code and runs tests | "Build and test code without managing build servers" | Pay only while builds run |
| **CodeDeploy** | Automates deployments to EC2, on-premises, Lambda and ECS | "Blue/green or rolling deployments" | Automatic rollback on failure |
| **CodePipeline** | Orchestrates CI/CD: source, build, test, deploy | "Continuous delivery pipeline" | Ties together CodeBuild, CodeDeploy, GitHub and others |
| **CodeArtifact** | Package repository for npm, Maven, PyPI and more | "Store and share software packages" | Can proxy and cache public repositories |

## End-user computing

| Service | What it does | Exam cue | Gotcha |
|---|---|---|---|
| **WorkSpaces** | Managed virtual desktops (DaaS) | "Provide virtual desktops to remote employees" | Full Windows or Linux desktops |
| **AppStream 2.0** | Streams individual desktop applications to a browser | "Stream a specific application to users" | Apps, not full desktops (that's WorkSpaces) |
| **Amazon Connect** | Cloud contact center | "Set up a customer contact center" | Integrates with Lex and Transcribe |

## IoT & other

| Service | What it does | Exam cue | Gotcha |
|---|---|---|---|
| **IoT Core** | Connects IoT devices over MQTT and routes their data with rules | "Connect millions of IoT devices" | Rules engine sends data to Lambda, Kinesis, DynamoDB, S3 |
| **IoT Greengrass** | Runs Lambda functions and containers on edge devices, even offline | "Process IoT data locally at the edge" | Syncs with the cloud when connected |
| **SES** | Sends transactional and marketing email | "Send emails from an application" | New accounts start in a sandbox and must request production access |
| **Kinesis Video Streams** | Ingests, stores and processes video streams from cameras and devices | "Stream video from security cameras for analysis" (often with Rekognition Video) | Kinesis Data Streams is for data records, not video |
| **MediaConvert** (and Elastic Transcoder) | File-based video transcoding into formats and resolutions for different devices | "Convert uploaded videos into multiple formats" | Elastic Transcoder is the older service, retired in favor of MediaConvert; old questions may still name it |
