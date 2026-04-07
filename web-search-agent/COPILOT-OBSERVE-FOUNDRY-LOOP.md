---
title: "Getting Started: Code-First Observability in VS Code"
description: "Set up and run a code-first Foundry observability and evaluation loop in VS Code using Copilot skills, from local test to deploy, trace analysis, and optimization."
author: fishah
ms.author: fishah
ms.date: 04/07/2026
ms.topic: how-to
ms.service: azure-ai-foundry
ms.custom: doc-kit-assisted
---

# Getting Started: Code-First Observability in VS Code

This guide is based on your workflow README and shows how Copilot uses the Foundry skill set to run an observability loop for hosted agents.

The example agent is the web-search-agent sample in this workspace.

## What this loop covers

The Copilot-driven observability loop in this workflow is:

1. Set up the plugin and skills so Copilot can invoke Foundry capabilities.
2. Run the agent locally and verify behavior.
3. Deploy to Foundry.
4. Evaluate and analyze run quality.
5. Optimize instructions or configuration.
6. Re-run evaluation and compare.

> [!IMPORTANT]
> Improvement is only validated when the optimized version is evaluated against the same dataset and evaluator set as the baseline.

## Prerequisites

### Cloud resources

- Foundry project endpoint.
- Azure Container Registry in the same resource group.
- Foundry managed identity permission to pull from ACR (AcrPull).
- Deployed model such as gpt-4o-mini or gpt-4.1-mini.
- Bing grounding connection for this sample.

### Local tools

- Python
- Azure CLI
- Azure Developer CLI
- VS Code with Copilot Chat

## 1. Set up the plugin and skill routing

In a new empty folder, use Copilot Chat to clone and set up your plugin repo so the Foundry skills are available in fresh sessions.

Prompt pattern:

```text
Git clone this repo (https://github.com/XOEEst/GitHub-Copilot-for-Azure) for me, and use the CONTRIBUTING.md file to setup local development test. Please also create a junction link at ~/.agents/skills/microsoft-foundry pointing to my local repo's plugin/skills/microsoft-foundry so VS Code Copilot Chat picks up live changes.
```

After setup, start a new Copilot Chat session so skill discovery reloads.

### Known setup issues

1. Skill context overflow can hide the microsoft-foundry skill.
2. Skill updates may require switching extension versions before reinstalling.

Overflow mitigation path:

```text
Ctrl + Shift + P -> Configure Skills -> remove some unrelated azure* skills.
```

Extension caveat:

- Deleting the skill install folder and reinstalling the same extension version may not reload updated skills.
- Switch to a different extension version first, then switch back.

If the Foundry skill does not appear, reduce unrelated enabled skills and restart the chat session.

## 2. Run the web-search-agent locally

Use Copilot Chat to fetch and run the sample.

Prompt pattern:

```text
Can you download from https://github.com/microsoft-foundry/foundry-samples/tree/main/samples/python/hosted-agents/agent-framework/web-search-agent and test locally? Note: upgrade the azure-ai-agentserver-agentframework package to 1.0.0b14 for a known bug fix.
```

Set environment values in local configuration:

```text
AZURE_AI_PROJECT_ENDPOINT=https://luechen-swedencentral-foundry.services.ai.azure.com/api/projects/luechen-sc-fdp-1
AZURE_AI_MODEL_DEPLOYMENT_NAME=gpt-4o-mini
BING_GROUNDING_CONNECTION_ID=/subscriptions/7b43cfa1-da92-48cc-865d-5499466b3b5c/resourceGroups/rg-luechen-swedencentral/providers/Microsoft.CognitiveServices/accounts/luechen-swedencentral-foundry/projects/luechen-sc-fdp-1/connections/aprilkbinggroundingyb02d8
```

Then validate with a live query, for example:

```text
What is the latest news in AI?
```

## 3. Deploy to Foundry

From the same workflow, ask Copilot to deploy using your target agent name.

Prompt pattern:

```text
Deploy this to Foundry, using agent name "<your-agent-name>"
```

This sample contains deployment automation for Windows and Linux/macOS:

:::code language="powershell" source="scripts/deploy-optimized-v2.ps1" id="deploy_optimized_windows":::

```output
Building and deploying optimized agent <agent-name>:<timestamp>...
Step 1: Building image in ACR...
Step 2: Image built at: <acr-name>.azurecr.io/<agent-name>:<timestamp>
Step 3: Creating agent version 2...
Agent v2 deployment complete!
```

:::code language="bash" source="scripts/deploy-optimized-v2.sh" id="deploy_optimized_linux":::

```output
Building and deploying optimized agent <agent-name>:<timestamp>...
Step 1: Building image in ACR...
Step 2: Image built at: <acr-name>.azurecr.io/<agent-name>:<timestamp>
Step 3: Creating agent version 2...
Agent v2 deployment complete!
```

## 4. Verify Copilot is using Foundry skill capabilities

After deployment, Copilot should start offering evaluate, analyze, and optimize actions.

Verify the microsoft-foundry skill is active by checking the Copilot Chat skill tag in the response header.

## 5. Run the observe loop: evaluate, analyze, optimize

Use the baseline run and optimization artifacts in this repository to structure loop execution.

Primary artifacts:

- `.foundry/agent-metadata.yaml`
- `.foundry/OPTIMIZATION_LOG.md`
- `.foundry/results/dev/eval_00e6079ef4c24ec0a324d929e02bcbd3/evalrun_1a87432206a740248645c2d2eb48731c.json`
- `.foundry/results/dev/Phase2-Local-Seed-Eval.json`
- `.foundry/evaluators/optimized_instructions_v2.md`

Baseline outcomes captured in this sample:

- Overall quality: 65%
- Safety (indirect attack): 100%
- Key weak areas: relevance, task adherence, intent resolution

Optimization in this sample focused on:

1. Intent clarification rules
2. Citation format consistency
3. Search decision guidance
4. Safer refusal behavior
5. Multi-step response structure

## 6. Advanced observe scenarios

### Custom evaluator ideation

Prompt pattern:

```text
Can you suggest some custom evaluators for this agent?
```

### Trace analysis

Prompt patterns:

```text
Give me an overview of agent run summary in the recent 1 month, and highlight issues worth attention.
```

```text
Tell me more about response id <response-id> in recent 1 month.
```

Example:

```text
Tell me more about response id resp_6a075cb4b8f61c7100698aac8fb9108190a7b7dd5aaf224840 in recent 1 month.
```

### Dataset from traces

When dataset MCP connectivity is limited, use local dataset staging first and then register to storage-backed datasets when available.

Prompt patterns:

```text
Can you create a dataset from traces of "hosted-agent-022-001" agent?
```

```text
Can you check which agents have a good combination of traces and evaluation results in App Insights? Foundry project: https://luechen-swedencentral-foundry.services.ai.azure.com/api/projects/luechen-sc-fdp-1
```

## 7. Troubleshooting

### Azure CLI unavailable

If Azure CLI is not installed, deployment and remote eval actions will fail until CLI is installed and authenticated.

### Local dataset upload constraints

If the eval surface cannot directly accept local JSONL, upload to configured storage and register dataset URI before rerunning comparisons.

### Skill not selected

If microsoft-foundry is not selected, reduce unrelated enabled skills and restart a new chat session.

## Operational checklist

1. Confirm Foundry skill availability in chat.
2. Run local validation against the hosted endpoint.
3. Deploy to Foundry with a versioned image tag.
4. Run baseline evaluation and save eval/run IDs.
5. Analyze failure patterns from evaluator outputs.
6. Apply targeted optimization.
7. Re-evaluate on the same dataset.
8. Promote only when quality gates improve and safety remains stable.

## Appendix: Improve the skill with Copilot self-reflection

If Copilot does not follow skill instructions as expected:

1. Ask why the expected skill behavior was not followed.
2. Ask for suggestion-only improvements to the microsoft-foundry skill.
3. Apply selected changes to plugin skill files and retest in a new chat session.

## Filing bugs

File bugs under your internal bug bash feature tree using the team template.

## Related content

- [Workspace sample README](README.md)
- [Agent implementation](main.py)
- [Agent deployment contract](agent.yaml)
- [Optimization summary](.foundry/OPTIMIZATION_LOG.md)
- [Evaluation metadata](.foundry/agent-metadata.yaml)
