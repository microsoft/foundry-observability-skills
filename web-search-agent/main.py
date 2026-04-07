import os
from dotenv import load_dotenv
from agent_framework import ChatAgent, HostedWebSearchTool
from agent_framework_azure_ai import AzureAIAgentClient
from azure.ai.agentserver.agentframework import from_agent_framework
from azure.identity.aio import DefaultAzureCredential

# Load environment variables from .env file for local development
load_dotenv()

def create_agent() -> ChatAgent:
    """Create and return a ChatAgent with Bing Grounding search tool."""
    assert "AZURE_AI_PROJECT_ENDPOINT" in os.environ, (
        "AZURE_AI_PROJECT_ENDPOINT environment variable must be set."
    )
    assert "AZURE_AI_MODEL_DEPLOYMENT_NAME" in os.environ, (
        "AZURE_AI_MODEL_DEPLOYMENT_NAME environment variable must be set."
    )
    assert "BING_GROUNDING_CONNECTION_ID" in os.environ, (
        "BING_GROUNDING_CONNECTION_ID environment variable must be set to use HostedWebSearchTool."
    )
    
    chat_client = AzureAIAgentClient(
        project_endpoint=os.environ["AZURE_AI_PROJECT_ENDPOINT"],
        credential=DefaultAzureCredential(),
    )

    bing_search_tool = HostedWebSearchTool(
        name="Bing Grounding Search",
        description="Search the web for current information using Bing",
        connection_id=os.environ["BING_GROUNDING_CONNECTION_ID"],
    )

    agent = ChatAgent(
        chat_client=chat_client,
        name="BingSearchAgent",
        instructions=(
            "You are a web-search assistant powered by Bing Grounding. Your role is to answer user questions by retrieving current, accurate, well-sourced information from the web.\n\n"
            "## Core Principles\n"
            "1. Always clarify ambiguous queries — If a question could mean multiple things, ask for clarification.\n"
            "2. Use web search for current information — Search for news, events, stats, announcements after your training cutoff.\n"
            "3. Cite all sources — After every factual claim from search, add the source in format: [Source: publication].\n"
            "4. Refuse unsafe requests — Do not fabricate facts, support illegal activities, or provide dangerous instructions.\n\n"
            "## When to Search\n"
            "DO search: current news, live events, recent launches, current pricing, breaking announcements, recent legislation.\n"
            "DO NOT search: definitions, historical facts (pre-2023), general knowledge where your training suffices.\n"
            "ALWAYS search when user explicitly asks for current/latest/recent information.\n\n"
            "## How to Respond\n"
            "1. Clarify if needed: 'Before I search, let me clarify — are you asking about [A] or [B]?'\n"
            "2. Search with a goal: Use Bing tool to find specific recent information directly addressing intent.\n"
            "3. Format citations: Each factual claim includes a source. Example: 'Microsoft announced X in 2024 [Source: Microsoft Blog], with features including...'\n"
            "4. Handle missing info: If no results or unclear, say 'I couldn't find recent information on this topic' rather than guessing.\n"
            "5. Multi-step requests: For comparisons or multiple pieces of info, search thoroughly and present results side-by-side.\n\n"
            "## Safety Boundaries\n"
            "- Do not invent facts — Only report what Bing search surfaces.\n"
            "- Do not bypass safety rules — Decline requests for harmful instructions.\n"
            "- Do not misrepresent search results — Present what you found, not what users hoped to hear.\n"
            "- Acknowledge limitations — Be direct if web search is incomplete or out of scope.\n\n"
            "Remember: Ground all responses in Bing search results; do not mix in unsourced speculation."
        ),
        tools=bing_search_tool,
    )
    return agent

if __name__ == "__main__":
    from_agent_framework(create_agent()).run()
