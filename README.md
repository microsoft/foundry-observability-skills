# Getting Started: Code-First Observability in VS Code


The example agent is the web-search-agent sample found here: [Foundry Samples](samples/python/hosted-agents/agent-framework/web-search-agent)

## What this loop covers

The Copilot-driven observability loop in this workflow is:

1. Set up the extension and skills so Copilot can invoke Foundry capabilities.
2. Run the agent locally and verify behavior.
3. Deploy to Foundry.
4. Evaluate and analyze run quality.
5. Optimize instructions or configuration.
6. Re-run evaluation and compare.



## Prerequisites

### Cloud resources

- Foundry project endpoint.
- Github Copilot subscription.
- Azure Container Registry in the same resource group.
- Foundry managed identity permission to pull from ACR (AcrPull).
- Deployed model such as gpt-4o-mini or gpt-4.1-mini.
- Bing grounding connection (only if using this sample). 
### Local tools

- Python
- Azure CLI
- Azure Developer CLI
- VS Code with Copilot Chat

## 1. Setup

- Download the following from marketplace:
    - [AI Toolkit](https://marketplace.visualstudio.com/items?itemName=ms-windows-ai-studio.windows-ai-studio)
    - [GitHub Copilot in Azure](https://marketplace.visualstudio.com/items?itemName=ms-azuretools.vscode-azure-github-copilot)
- The observability skill should automatically be able to load and guide your flow now from Copilot chat.


### Known setup issues

1. Skill context overflow can hide the microsoft-foundry skill.
2. Ensure the skill is loaded by `Ctrl+Shift+P` and selecting `@azure: Install Azure Skills Globally`


## 2. Run the web-search-agent locally

Use Copilot Chat to fetch and run the sample.

Prompt pattern:

```text
Can you download from: https://github.com/microsoft-foundry/foundry-samples/tree/main/samples/python/hosted-agents/agent-framework/web-search-agent and test locally? 
```



```text
Then validate with a live query, for example:
What is the latest news in AI?
```

## 3. Deploy to Foundry

Set environment values in local configuration:

![From founry portal](./image.png)

```
AZURE_AI_PROJECT_ENDPOINT= ENTER_YOUR_ENDPOINT
AZURE_AI_MODEL_DEPLOYMENT_NAME= gpt-4o-mini
BING_GROUNDING_CONNECTION_ID= ENTER_YOUR_CONNECTION_ID
```

From the same workflow, ask Copilot to deploy using your target agent name.

Prompt pattern:

```text
Deploy this to Foundry, using agent name "<your-agent-name>"
```

This sample contains deployment automation for Windows and Linux/macOS:


```output
Building and deploying optimized agent <agent-name>:<timestamp>...
Step 1: Building image in ACR...
Step 2: Image built at: <acr-name>.azurecr.io/<agent-name>:<timestamp>
Step 3: Creating agent version 2...
Agent v2 deployment complete!
```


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

Primary artifacts that will be added to your workspace:

- `.foundry/agent-metadata.yaml`
- `.foundry/OPTIMIZATION_LOG.md`
- `.foundry/results/dev/eval.json`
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

File bugs under in this repo. We also welcome all feedback on this experience.
## Related content

- [Workspace sample README](README.md)
- [Agent implementation](main.py)
- [Agent deployment contract](agent.yaml)

