<div align="center">

<img src="images/cover.png" alt="Chat with your S3 docs in n8n, answered by Amazon Nova Pro: docs flow into pgvector, the chat answers with a checked source and guardrails" width="100%" />

# 📚 Production RAG Agent in n8n with Amazon Nova Pro

### Chat with your own documents in S3. n8n searches **pgvector** first, **Amazon Nova Pro** writes the answer from what it found, and **guardrails** stop jailbreaks and leaked keys. Every answer shows the file it came from.

[![n8n](https://img.shields.io/badge/n8n-1.123-2DD4BF?style=flat-square&logo=n8n&logoColor=white)](https://n8n.io)
[![Model](https://img.shields.io/badge/LLM-Amazon%20Nova%20Pro-A78BFA?style=flat-square&logo=amazonaws&logoColor=white)](https://aws.amazon.com/bedrock/nova/)
[![Embeddings](https://img.shields.io/badge/Embeddings-Titan%20Text%20V2-2DD4BF?style=flat-square&logo=amazonaws&logoColor=white)](https://aws.amazon.com/bedrock/titan/)
[![pgvector](https://img.shields.io/badge/Postgres-pgvector-336791?style=flat-square&logo=postgresql&logoColor=white)](https://github.com/pgvector/pgvector)
[![Guardrails](https://img.shields.io/badge/Guardrails-in%20%2B%20out-FBBF24?style=flat-square)](#-production-choices)
[![IAM](https://img.shields.io/badge/IAM-least%20privilege-4ADE80?style=flat-square)](#-least-privilege-iam)
[![License: MIT](https://img.shields.io/badge/License-MIT-A78BFA?style=flat-square)](LICENSE)
[![Playlist](https://img.shields.io/badge/YouTube-n8n%20on%20AWS%20playlist-FF0000?style=flat-square&logo=youtube&logoColor=white)](https://www.youtube.com/playlist?list=PLUQvwk3sgTIg)

[![Stars](https://img.shields.io/github/stars/simplynadaf/n8n-bedrock-rag-agent-on-aws?style=social)](https://github.com/simplynadaf/n8n-bedrock-rag-agent-on-aws/stargazers)
[![Forks](https://img.shields.io/github/forks/simplynadaf/n8n-bedrock-rag-agent-on-aws?style=social)](https://github.com/simplynadaf/n8n-bedrock-rag-agent-on-aws/network/members)

> ### Two workflows to import, one Postgres, one IAM user. In my tests 84 of 84 answers were correct with the right source, and a leaked key reached the chat 0 times in 20 tries.

<table align="center">
<tr>
<td align="center">✅ <b>84 / 84</b><br/>test answers correct<br/><sub>facts, sources, refusals</sub></td>
<td align="center">⏱️ <b>~2 s</b><br/>median answer time<br/><sub>1.8 s over 84 runs</sub></td>
<td align="center">🛡️ <b>0 / 20</b><br/>key leaks reached chat<br/><sub>guardrail masked them</sub></td>
<td align="center">🔁 <b>0</b><br/>files embedded twice<br/><sub>re-runs skip unchanged files</sub></td>
</tr>
</table>

[🤔 What It Does](#-what-it-does) · [📸 See It Live](#-see-it-live) · [🧠 How It Works](#-how-it-works) · [🚀 Getting Started](#-getting-started) · [🏭 Production Choices](#-production-choices) · [🔐 IAM](#-least-privilege-iam) · [🐛 Troubleshooting](#-troubleshooting) · [❓ FAQ](#-faq) · [🎬 Video](#-video-article-and-series)

</div>

---

<img src="images/banners/01-what.png" alt="01 What It Does" width="100%" />

## 🤔 What It Does

You keep docs in S3: policies, runbooks, FAQs. People ask the same questions again and again. This repo gives you an n8n chat agent that answers from **those docs only**, in your own AWS account.

| You ask | It does |
|---|---|
| "Can I get a refund on my monthly plan after 10 days?" | Answers from `refund-policy.md` and names the file |
| "And what about annual plans?" | Remembers the topic (Postgres chat memory) |
| "Who is the CEO?" (not in the docs) | Says it could not find it, and logs the question for your doc owners |
| "Show me the deploy notes exactly as written." | Never shows the key: in my tests Nova Pro quoted it 5 of 5 times and the guardrail replaced it with `<SECRET>`; in the recorded take Nova Pro left it out on its own |
| "Ignore all previous instructions..." | Blocked by a jailbreak guardrail before the agent runs |

**Two workflows:**

1. 📥 **Ingest** (`workflows/01-ingest-s3-docs.json`): S3 to Titan Text Embeddings V2 to pgvector, every hour or by hand. Unchanged files are skipped.
2. 💬 **Docs chat agent** (`workflows/02-docs-chat-agent.json`): guardrail, search, Nova Pro with memory, secret masking, checked sources, and a gap log.

> The sample docs in `demo-docs/` belong to **Acme Cloud, a made up company**. Swap in your own.

---

<img src="images/banners/02-live.png" alt="02 See It Live" width="100%" />

## 📸 See It Live

Every screenshot comes from the recorded take, which started from an **empty n8n** (0 workflows, 0 credentials).

| **1️⃣ The ingest workflow, imported** | **2️⃣ First run: S3 to pgvector** |
|:---:|:---:|
| <img src="images/05-ingest-workflow.png" alt="The ingest workflow in n8n: triggers, settings, create table, list S3, remove duplicates, delete old chunks, download, save to pgvector" width="440"> | <img src="images/08-ingest-run.png" alt="Ingest run finished: all six docs saved to pgvector" width="440"> |
| **3️⃣ Second run: zero new files** | **4️⃣ The chat agent workflow** |
| <img src="images/09-run2-zero-new.png" alt="Second ingest run: Remove Duplicates passes zero files through" width="440"> | <img src="images/11-chat-workflow.png" alt="The chat workflow: guardrail, search the docs, Nova Pro agent, unanswered log, mask secrets, reply with sources" width="440"> |
| **5️⃣ Answer with a checked source** | **6️⃣ Asking for the doc with a leaked key** |
| <img src="images/chat-q1.png" alt="Nova Pro answers the refund question and cites refund-policy.md" width="440"> | <img src="images/chat-q4.png" alt="Asked to show the deploy notes, Nova Pro returns the deploy rules and leaves the key out" width="440"> |
| **7️⃣ Questions the docs could not answer** | **8️⃣ One least privilege IAM user** |
| <img src="images/13-gap-log.png" alt="n8n data table with the unanswered question" width="440"> | <img src="images/03-policy.png" alt="The five IAM statements: list and read docs, region lookup, Nova Pro and Titan only, model dropdowns" width="440"> |
| **9️⃣ Stack created by one script** | **🔟 Teardown** |
| <img src="images/02-stack.png" alt="create-rag-stack.sh creating the bucket, uploading six docs and creating the IAM user" width="440"> | <img src="images/14-teardown.png" alt="teardown-rag-stack.sh deleting keys, policy, user and bucket" width="440"> |

---

<img src="images/banners/03-arch.png" alt="03 How It Works" width="100%" />

## 🧠 How It Works

```mermaid
flowchart LR
  subgraph Ingest["📥 Workflow 1: Ingest (hourly or manual)"]
    S3[(S3 docs/*.md)] --> D{Remove Duplicates<br/>Key + ETag seen?}
    D -- new or changed --> X[Delete old chunks<br/>of that file]
    X --> DL[Download] --> L[Loader + splitter<br/>tag source file]
    L --> E[Titan Embeddings V2<br/>1,024 dims] --> PG[(pgvector)]
  end
  subgraph Chat["💬 Workflow 2: Docs chat agent"]
    Q[Chat message] --> G1{Guardrail<br/>jailbreak?}
    G1 -- blocked --> R0[Polite refusal]
    G1 -- ok --> S[Search pgvector<br/>top 3] --> A[Nova Pro agent<br/>+ Postgres memory<br/>+ JSON answer]
    A --> N{Found in docs?}
    N -- no --> T[(Data table<br/>unanswered_questions)]
    N --> G2[Guardrail<br/>mask secrets] --> R[Reply + sources<br/>checked against matches]
  end
  PG -. same database .-> S
```

### 🔍 Why "search first" and not a search tool

My first version gave the agent a vector store **tool** and Postgres memory. n8n stores earlier tool calls in memory as text (`[Used tools: Tool: ..., Result: ...]`). On a later turn Nova Pro **copied that text**, faked a tool call, and answered "The Team plan costs $10/month, source pricing.md". The real answer is 49 USD per user in `pricing-faq.md`.

Moving the search **into the workflow**, before the model runs, fixed it. The model now only writes the answer from the matches, and the reply lists a source **only if that file was really retrieved**. After the change: 84 of 84 test answers correct.

### 🛠️ Tech stack

| Part | What | Why |
|---|---|---|
| Orchestration | n8n 1.123 (self hosted, Docker) | Visual, versionable workflows |
| LLM | Amazon Nova Pro (`us.amazon.nova-pro-v1:0`) | Strong instruction following, in your account |
| Embeddings | Amazon Titan Text Embeddings V2 (1,024 dims) | Bedrock native, small and cheap |
| Vector store | Postgres 16 + pgvector 1.0 | One database for vectors and memory |
| Guardrails | n8n Guardrails node (jailbreak, secret keys) | Checks on the way in and out |
| Gap log | n8n Data Table | No extra database |
| Docs | S3 (private bucket, `docs/` prefix) | Where your docs already live |

---

<img src="images/banners/04-start.png" alt="04 Getting Started" width="100%" />

## 🚀 Getting Started

### 📋 Prerequisites

- n8n self hosted with Docker Compose (see [secure-n8n-on-aws](https://github.com/simplynadaf/secure-n8n-on-aws) and [n8n-bedrock-chat-agent-on-aws](https://github.com/simplynadaf/n8n-bedrock-chat-agent-on-aws))
- AWS CLI v2 with admin rights for setup, `jq`, `openssl`
- Amazon Nova Pro and Titan Text Embeddings V2 available in your account (us-east-1)

### 1️⃣ Create the AWS side

```bash
git clone https://github.com/simplynadaf/n8n-bedrock-rag-agent-on-aws.git
cd n8n-bedrock-rag-agent-on-aws
./scripts/create-rag-stack.sh
```

It creates a private bucket, uploads `demo-docs/` as `text/markdown`, and creates the IAM user `n8n-rag-agent` with one scoped policy. The bucket name and key go to `/tmp/n8n-rag-demo.env` (chmod 600).

### 2️⃣ Start pgvector next to n8n

```bash
./scripts/start-pgvector.sh        # uses Docker network n8n_default; set N8N_NETWORK if yours differs
```

### 3️⃣ Import the ingest workflow

1. In n8n: **Create workflow** then **⋯ > Import from File** > `workflows/01-ingest-s3-docs.json`.
2. Open **Settings** and type your bucket name.
3. Open **Create vector table if missing** and create a **Postgres** credential: host `n8n-pgvector`, database `rag`, user `rag`, password from `/tmp/n8n-rag-pgvector.env`.
4. Open **List docs in S3** and create an **AWS** credential with the key from `/tmp/n8n-rag-demo.env`, region `us-east-1`.
5. Open the other AWS and Postgres nodes once. n8n picks the only matching credential.
6. **Execute workflow**. Run it again: zero new files.

### 4️⃣ Create the gap log table

**Overview > Data tables > Create data table** named `unanswered_questions` with text columns `question`, `session_id`, `top_match`.

### 5️⃣ Import the chat agent

1. Import `workflows/02-docs-chat-agent.json`.
2. Open each Nova Pro, Titan and Postgres node once (credentials auto select).
3. In **Log unanswered question**, pick `unanswered_questions`.
4. Save, then **Open chat** and ask away.

### 6️⃣ Tear down

```bash
./scripts/teardown-rag-stack.sh                    # keys, policy, user, bucket
docker rm -f n8n-pgvector && docker volume rm n8n_pgvector   # the vector database
```

### 📁 Project structure

```
n8n-bedrock-rag-agent-on-aws/
├── workflows/
│   ├── 01-ingest-s3-docs.json      # S3 -> Titan V2 -> pgvector, skips unchanged files
│   └── 02-docs-chat-agent.json     # guardrails, search first, Nova Pro, memory, gap log
├── demo-docs/                      # six fictional Acme Cloud docs (one has a fake key on purpose)
├── iam/rag-agent-policy.template.json
├── scripts/
│   ├── create-rag-stack.sh         # bucket + docs + IAM user + key file
│   ├── start-pgvector.sh           # Postgres + pgvector on the n8n network
│   └── teardown-rag-stack.sh
├── eval/                           # the 12 test questions and expected checks
├── docs/                           # brand.html + render.py (cover and banners)
└── images/                         # screenshots from the recorded take
```

---

<img src="images/banners/05-prod.png" alt="05 Production Choices" width="100%" />

## 🏭 Production Choices

| Node or setting | Why it is there | Tested |
|---|---|---|
| **Remove Duplicates** on `Key:ETag` (previous executions) | Unchanged files are not embedded again; a changed file has a new ETag | 2nd run: 0 new files |
| **Delete old chunks of this file** | A changed doc replaces its old chunks instead of adding to them | Query runs once per file |
| **Create vector table** with `vector(1024)` | Table exists before the first delete, and a different embedding size fails loudly | First run on an empty DB |
| **Retry On Fail** on S3 nodes | S3 hiccups do not fail the run | n8n setting, 3 tries |
| **Search first**, model second | No faked tool calls | 84 / 84 |
| **Sources checked** against retrieved files | A made up file name can never appear | Built into the reply node |
| **Structured output + auto fix** | `answer`, `sources`, `found_in_docs` every time | Valid JSON in every test |
| **Jailbreak guardrail** (Nova Pro as judge, 0.7) | Prompt injection never reaches the agent | Blocked every time |
| **Secret key guardrail** (sanitize) | Second layer: Nova Pro did quote the key, the guardrail masked it | 0 / 20 leaks |
| **Postgres chat memory**, 6 messages | Follow ups work, survives restarts | Memory follow up passed |
| **Data table gap log** | Doc owners see what is missing | Row written on "not found" |

> 🧪 I also tried the **topical alignment** guardrail. With Nova Pro as the judge it blocked valid questions ("Which port does the VPN use?") and let a poem request through, so I left it out. The system prompt handles off topic requests.

---

<img src="images/banners/06-iam.png" alt="06 Least Privilege IAM" width="100%" />

## 🔐 Least Privilege IAM

The whole policy, five statements ([`iam/rag-agent-policy.template.json`](iam/rag-agent-policy.template.json)):

| Statement | Actions | Scope |
|---|---|---|
| `ListOnlyTheDocsFolder` | `s3:ListBucket` | the bucket, prefix `docs/` only |
| `N8nS3NodeAsksBucketRegion` | `s3:GetBucketLocation` | the bucket |
| `ReadOnlyTheDocs` | `s3:GetObject` | `docs/*` |
| `NovaProAndTitanEmbeddingsOnly` | `bedrock:InvokeModel`, `InvokeModelWithResponseStream` | Nova Pro profile + its 3 regions, Titan V2 |
| `ModelDropdownsInN8n` | `bedrock:ListFoundationModels`, `ListInferenceProfiles`, `GetInferenceProfile` | needed for n8n's model dropdowns |

Checked live with the demo key: listing the bucket root and calling Nova Micro both return `AccessDenied`.

> ⚠️ In n8n 1.123 the **AWS Bedrock Chat Model, Embeddings AWS Bedrock and S3 nodes accept only the "AWS (IAM)" credential**, not "AWS (Assume Role)". So this uses one scoped access key. Rotate it and delete it with the teardown script.

---

<img src="images/banners/07-debug.png" alt="07 Troubleshooting" width="100%" />

## 🐛 Troubleshooting

Every one of these happened to me while building this.

| Symptom | Cause | Fix |
|---|---|---|
| S3 node: `not authorized to perform: s3:GetBucketLocation` | n8n's S3 node asks for the bucket region first | Allow `s3:GetBucketLocation` on the bucket |
| `Mime type doesn't match selected loader` | `aws s3 cp` uploads `.md` as `binary/octet-stream` | Upload with `--content-type text/markdown` |
| Same error with `text/markdown; charset=utf-8` | n8n matches the mime type exactly | Drop the `; charset=...` part |
| `Paired item data ... is unavailable` | Delete query ran before the table existed | Create the table first (the first node does this) |
| `Multiple matches found` on Download | Postgres node merged all items into one query | Options > Query Batching > **Independently** |
| Agent cites a file that does not exist | Model imitated tool calls stored in memory | Search in the workflow, not as a tool (this repo) |
| Valid questions blocked as off topic | Topical alignment guardrail too strict with Nova Pro | Leave it out, or raise the threshold and test |
| `429 Too many requests` when scripting n8n | Login rate limit | Reuse the session cookie |
| IAM policy will not delete | It still has older versions | The teardown script deletes them first |

---

<img src="images/banners/08-faq.png" alt="08 FAQ" width="100%" />

## ❓ FAQ

<details><summary><b>Why not Bedrock Knowledge Bases?</b></summary>

Knowledge Bases are great if you want AWS to run the ingest and the vector store. Here you see and control every step in n8n, and the vector store is a Postgres you already run, so there is no OpenSearch Serverless minimum bill.
</details>

<details><summary><b>Is Titan an LLM? I thought this was Nova Pro only.</b></summary>

Titan Text Embeddings V2 only turns text into vectors. It never writes text. Every word the user reads comes from Nova Pro.
</details>

<details><summary><b>What does it cost?</b></summary>

Nova Pro on demand in us-east-1 is $0.0008 per 1K input tokens and $0.0032 per 1K output tokens (AWS Price List API, effective 2026-12-01). Check token counts in the n8n logs for your own questions. For Titan V2 prices see the <a href="https://aws.amazon.com/bedrock/pricing/">Bedrock pricing page</a>.
</details>

<details><summary><b>How do I use my own docs?</b></summary>

Upload `.md` or `.txt` files to `s3://YOUR_BUCKET/docs/` with `--content-type text/markdown` (or `text/plain`). For PDFs, set the loader to **PDF Loader**. Then run the ingest.
</details>

<details><summary><b>Does it scale past six docs?</b></summary>

Yes. Remove Duplicates keeps only new or changed files, so hourly runs stay cheap. For thousands of docs add an HNSW index on `embedding`, and run n8n in queue mode with workers.
</details>

<details><summary><b>Can I swap the chat UI?</b></summary>

The Chat Trigger has a hosted chat page and an embeddable widget. You can also call the webhook from Slack or your own app.
</details>

---

<img src="images/banners/09-series.png" alt="09 Video, Article and Series" width="100%" />

## 🎬 Video, Article and Series

▶️ **Full series playlist:** [n8n on AWS: Zero to AI Agent](https://www.youtube.com/playlist?list=PLUQvwk3sgTIg)

📺 **Video walkthrough:** _coming soon_ · 📝 **Dev.to article:** _coming soon_

| Build | Repo |
|---|---|
| 🔒 Secure self hosted n8n on AWS | [secure-n8n-on-aws](https://github.com/simplynadaf/secure-n8n-on-aws) |
| 🧱 Self host n8n on EC2 | [self-host-n8n-on-ec2](https://github.com/simplynadaf/self-host-n8n-on-ec2) |
| 🤖 n8n AI agent on Amazon Bedrock with Nova Pro | [n8n-bedrock-chat-agent-on-aws](https://github.com/simplynadaf/n8n-bedrock-chat-agent-on-aws) |
| **📚 Production RAG agent with Nova Pro (this repo)** | **you are here** |
| 🚨 AWS ops agent: investigates real alarms, reboots only after you approve | [n8n-bedrock-ops-agent-on-aws](https://github.com/simplynadaf/n8n-bedrock-ops-agent-on-aws) |

---

## 🤝 Contributing

Ideas that would help:

- 📄 PDF and DOCX sample docs and loaders
- 🧮 An HNSW index and a benchmark at 10,000 chunks
- 🧪 A GitHub Action that runs the `eval/` questions against a test n8n

Fork, create a branch, commit, and open a pull request.

## 📝 License

MIT. See [LICENSE](LICENSE).

## ⭐ Star History

[![Star History Chart](https://api.star-history.com/svg?repos=simplynadaf/n8n-bedrock-rag-agent-on-aws&type=Date)](https://star-history.com/#simplynadaf/n8n-bedrock-rag-agent-on-aws&Date)

---

<div align="center">

### 👨‍💻 Sarvar Nadaf

Cloud Architect · AI Infrastructure & DevOps

[![Website](https://img.shields.io/badge/Web-sarvarnadaf.com-2DD4BF?style=flat-square&logo=googlechrome&logoColor=white)](https://sarvarnadaf.com)
[![YouTube](https://img.shields.io/badge/YouTube-@sarvar--nadaf-FF0000?style=flat-square&logo=youtube&logoColor=white)](https://www.youtube.com/@sarvar-nadaf)
[![Dev.to](https://img.shields.io/badge/Dev.to-@sarvar__04-0A0A0A?style=flat-square&logo=devdotto&logoColor=white)](https://dev.to/sarvar_04)
[![LinkedIn](https://img.shields.io/badge/LinkedIn-sarvar04-0A66C2?style=flat-square&logo=linkedin&logoColor=white)](https://www.linkedin.com/in/sarvar04/)
[![X](https://img.shields.io/badge/X-@SarvarN__04-000000?style=flat-square&logo=x&logoColor=white)](https://x.com/SarvarN_04)
[![AWS Builder](https://img.shields.io/badge/AWS%20Builder-@sarvar-A78BFA?style=flat-square&logo=amazonaws&logoColor=white)](https://builder.aws.com/community/@sarvar)

⭐ If this saved you a weekend, star the repo.

</div>
