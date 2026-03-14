# How Not To Be A Moron: ZZCode Development Principles

## The Problem This Doc Exists To Prevent

This project went from 6 working files to 77 bloated files across 19 milestones.
The result: the app can't even write a file when asked. 494 "passing" unit tests,
zero ability to do the ONE THING it's supposed to do.

This happened because:
1. Features were added without testing if the app actually works
2. Every pipeline run added more features instead of fixing basics
3. Nobody ever ran the app and asked it to do something simple
4. "Architecture" meant adding abstractions, not making things work
5. Unit tests tested individual functions, not the actual user experience

## The Rules

### Rule 1: The App Must Work Before You Add Anything

Before touching ANY code, run this:
```bash
echo "write a hello world script to hello.py" | npm run pipe
```

If the model doesn't call `write_file` and create the file, NOTHING ELSE MATTERS.
Not your test count. Not your type-check. Not your feature list. The app is broken.
Fix it.

### Rule 2: Test Like A User, Not Like A Developer

Unit tests are lies. They test functions in isolation. The user doesn't use functions
in isolation. The user types "write tetris to tetris.py" and expects a file.

The real test is pipe mode:
```bash
echo "hello" | npm run pipe                              # basic response
echo "write hello world to hello.py" | npm run pipe      # file creation
echo "read package.json" | npm run pipe                   # file reading
echo "find all .ts files in src" | npm run pipe           # file search
```

If these don't work, your 494 unit tests are worthless.

### Rule 3: Every Feature Costs Context Tokens

Local models have 128K context windows. The system prompt, tool definitions,
conversation history, and tool results ALL compete for this space.

Every tool definition you add (~100 tokens each) is 100 fewer tokens for the
model to think about the user's actual request.

This project had 14+ tool definitions eating ~1400 tokens before the user even
said anything. In an 8K context window, that's 17% gone on tool schemas the model
barely understands.

**The math:**
- 6 core tools × ~100 tokens = 600 tokens (acceptable)
- 14 tools × ~100 tokens = 1400 tokens (broken)
- System prompt: ~200 tokens
- Total overhead: ~800 tokens, or you're stealing from the model

### Rule 4: Fewer Files Is Better

Every file is:
- An import to manage
- A type dependency to maintain
- A potential circular reference
- Something to break when you refactor

6 source files that work > 77 source files that don't.

### Rule 5: No Feature Without A User Problem

Before adding a feature, answer: "What breaks for the user without this?"

- "Write file doesn't work" → CRITICAL, fix immediately
- "Can't cancel a stream" → HIGH, user is stuck
- "No web search" → WHO CARES, this is a coding assistant
- "No plugin system" → ABSOLUTELY NOT, fix the basics
- "No model routing" → ARE YOU KIDDING

### Rule 6: The System Prompt Must Be Forceful

Local models are not Claude. They need to be told 5 times to use tools. The system
prompt must:
- Explicitly say WHEN to use each tool (not "use tools proactively")
- Say "MUST call write_file" not "consider using write_file"
- Say "NEVER output code as text when asked to write a file"
- Give concrete examples of tool calls
- Be as SHORT as possible while being this forceful

### Rule 7: Ship What Works, Not What's Impressive

A version that can reliably:
1. Stream a response
2. Write a file when asked
3. Read a file when asked
4. Search for files
5. Run a command

Is infinitely more valuable than a version that has "18 built-in tools, MCP
support, plugin system, model routing, parallel execution, LSP integration,
session persistence, memory system" but can't write a file.

## The Pipeline's Job

- **Status**: Check if the app works. That's it.
- **Design**: 5 items max. Each with a pipe-mode acceptance test.
- **Architecture**: Modify existing files. Max 3 new files per milestone.
- **Develop**: Implement one thing. Test via pipe. Repeat.
- **Optimize**: Delete bloat. Reduce context cost.
- **Test**: Run pipe mode FIRST. Unit tests second.
- **Ship**: Don't ship if pipe mode fails. Period.

## How To Check If You're Being A Moron

Ask yourself:
1. Did I run the app and try what the user would try? → If no, you're being a moron.
2. Did I add a file? → It better be justified. Probably moronic.
3. Did I add a feature nobody asked for? → Moronic.
4. Did my change increase the token cost of tool definitions? → Probably moronic.
5. Did I mark something "done" without testing it via pipe mode? → Definitely moronic.
