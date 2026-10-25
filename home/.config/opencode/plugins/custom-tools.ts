// OpenCode 2 plugin: custom tools (ported from V1 tool/*.ts files).
// Preserves the V1 tool names: cursor-agent_ask, delegate_task,
// delegate_parallel, delegate_children.
import { Plugin } from "@opencode/plugin"

const WAIT_MS = 5 * 60 * 1000 // 5 minute cap, preserved from the V1 polling loop
const sleep = (ms: number) => new Promise((resolve) => setTimeout(resolve, ms))

type ToolInput = {
  name: string
  description: string
  input: unknown
  execute: (input: any, context: { sessionID: string }) => Promise<{ content: string }>
}

/**
 * Call cursor-agent CLI for deep research, second opinions, or bug fixing help.
 */
const cursorAgentAsk: ToolInput = {
  name: "cursor-agent_ask",
  description:
    "Call cursor-agent CLI for deep research, a second opinion, or help fixing a bug. " +
    "Pass all relevant context including your current findings and problem you're trying to solve. " +
    "This spawns an external AI agent (GPT-5/Cursor) that can provide a different perspective.",
  input: {
    type: "object",
    properties: {
      prompt: {
        type: "string",
        description: "The task and context to pass to cursor-agent. Include all relevant details.",
      },
    },
    required: ["prompt"],
    additionalProperties: false,
  },
  async execute(input: { prompt: string }) {
    try {
      const result = await Bun.$`cursor-agent -p ${input.prompt}`.text()
      return { content: `## Cursor Agent Response\n\n${result.trim()}` }
    } catch (error: any) {
      if (error.exitCode) {
        return { content: `Cursor agent failed (exit code ${error.exitCode}):\n${error.stderr || error.message}` }
      }
      return { content: `Error calling cursor-agent: ${error.message}` }
    }
  },
}

type DelegateTask = { title: string; prompt: string; agent?: string }

/**
 * Delegate one task to a subagent in a child session; resolves with the
 * subagent's final assistant text (or a timeout notice after 5 minutes).
 */
async function runChild(ctx: any, sessionID: string, task: DelegateTask): Promise<string> {
  const agentName = task.agent || "general"
  try {
    // Select the subagent on the child session instead of relying on V1 @mention parsing.
    const child = await ctx.session.create({
      title: task.title,
      parentID: sessionID,
      agent: agentName,
    })
    if (!child?.id) return `Error: Failed to create child session "${task.title}"`

    await ctx.session.prompt({
      sessionID: child.id,
      text: task.prompt,
    })

    // Wait for the child to go idle, but don't report a timeout as a completed result.
    let completed: boolean
    try {
      completed = await Promise.race([
        ctx.session.wait({ sessionID: child.id }).then(() => true),
        sleep(WAIT_MS).then(() => false),
      ])
    } catch {
      return `Child session "${task.title}" encountered an error.`
    }
    if (!completed) return `Child session "${task.title}" timed out after 5 minutes.`

    const messages = (await ctx.session.context({ sessionID: child.id })) as any[]
    const lastAssistant = [...messages].reverse().find((message) => message?.type === "assistant")
    const text = (lastAssistant?.content ?? [])
      .filter((part: any) => part.type === "text")
      .map((part: any) => part.text)
      .join("\n")

    return text
      ? `## Result from "${task.title}" (@${agentName})\n\n${text}`
      : `Child session "${task.title}" completed but no text response found.`
  } catch (error: any) {
    return `Error delegating to "${task.title}" (@${agentName}): ${error.message}`
  }
}

const delegateTask = (ctx: any): ToolInput => ({
  name: "delegate_task",
  description:
    "Delegate a task to a subagent in a new child session. " +
    "The subagent works independently and returns its result. " +
    "Use for complex subtasks that benefit from focused attention. " +
    "Child sessions are navigable with ctrl+right/ctrl+left.",
  input: {
    type: "object",
    properties: {
      title: { type: "string", description: "Short title for the child session (shown in UI)" },
      prompt: { type: "string", description: "Detailed task prompt with all necessary context" },
      agent: {
        type: "string",
        description: "Agent to use: 'general', 'explore', or a custom subagent name. Defaults to 'general'.",
      },
      wait: {
        type: "boolean",
        description: "Wait for completion and return result (default: true). Set false for fire-and-forget.",
      },
    },
    required: ["title", "prompt"],
    additionalProperties: false,
  },
  async execute(
    input: { title: string; prompt: string; agent?: string; wait?: boolean },
    context: { sessionID: string },
  ) {
    if (input.wait === false) {
      const agentName = input.agent || "general"
      const child = await ctx.session.create({
        title: input.title,
        parentID: context.sessionID,
        agent: agentName,
      })
      if (!child?.id) return { content: "Error: Failed to create child session" }
      await ctx.session.prompt({ sessionID: child.id, text: input.prompt })
      return {
        content: `Spawned child session "${input.title}" (${child.id}) with @${agentName}. Navigate with ctrl+right.`,
      }
    }
    return { content: await runChild(ctx, context.sessionID, input) }
  },
})

const delegateParallel = (ctx: any): ToolInput => ({
  name: "delegate_parallel",
  description:
    "Delegate multiple tasks to run in parallel child sessions. " +
    "All tasks start simultaneously and results are collected when all complete. " +
    "Ideal for independent subtasks that don't depend on each other.",
  input: {
    type: "object",
    properties: {
      tasks: {
        type: "array",
        description: "Array of tasks to run in parallel",
        items: {
          type: "object",
          properties: {
            title: { type: "string", description: "Short title for this task" },
            prompt: { type: "string", description: "Task prompt" },
            agent: { type: "string", description: "Agent to use (default: general)" },
          },
          required: ["title", "prompt"],
        },
      },
    },
    required: ["tasks"],
    additionalProperties: false,
  },
  async execute(input: { tasks: DelegateTask[] }, context: { sessionID: string }) {
    const results = await Promise.all(input.tasks.map((task) => runChild(ctx, context.sessionID, task)))
    const output = results.map((r) => `## Result\n\n${r}`).join("\n\n---\n\n")
    return {
      content: `# Parallel Tasks Complete (${results.length} task${results.length === 1 ? "" : "s"})\n\n${output}`,
    }
  },
})

const delegateChildren = (ctx: any): ToolInput => ({
  name: "delegate_children",
  description: "List all child sessions spawned from the current session. Shows their status and titles.",
  input: { type: "object", properties: {}, additionalProperties: false },
  async execute(_input: Record<string, never>, context: { sessionID: string }) {
    try {
      const page: any = await ctx.session.list({ parentID: context.sessionID, limit: 100 })
      // Defensive read: the page shape has varied across releases.
      const rows = Array.isArray(page) ? page : (page?.items ?? page?.data ?? [])
      if (!rows || rows.length === 0) return { content: "No child sessions found." }
      const lines = rows.map((s: any) => {
        const hasIdle = !!s?.time?.idle
        const status = s?.outcome ?? (hasIdle ? "idle" : "running")
        return `- **${s.title || "Untitled"}** (${s.id}) - Status: ${status}`
      })
      return { content: `# Child Sessions (${rows.length})\n\n${lines.join("\n")}` }
    } catch (error: any) {
      return { content: `Error listing children: ${error.message}` }
    }
  },
})

export default Plugin.define({
  id: "custom-tools",
  async setup(ctx) {
    await ctx.tool.transform((editor: { add: (tool: ToolInput) => void }) => {
      editor.add(cursorAgentAsk)
      editor.add(delegateTask(ctx))
      editor.add(delegateParallel(ctx))
      editor.add(delegateChildren(ctx))
    })
  },
})
