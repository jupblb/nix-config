def cap($n):
  if length > $n then .[0:$n] + "\n[\(length - $n) more characters cut]" else . end;

def text:
  if type == "string" then .
  elif type == "array" then map(select(.type == "text") | .text) | join("\n")
  else "" end;

def tag($name): first(capture("<\($name)>(?<v>[\\s\\S]*?)</\($name)>").v, "");

def notification:
  ">>> background task \(tag("task-id")) finished\n"
    + ([tag("summary"), (tag("result") | cap(4000))] | map(select(. != "")) | join("\n"));

def agent_message:
  first(
    capture("<agent-message from=\"(?<from>[^\"]*)\">\n(?<body>[\\s\\S]*?)\n</agent-message>"),
    { from: "?", body: . }
  )
  | if .body | startswith("[Subagent hand-back]") then
      ">>> report from subagent \(.from)\n"
        + (.body | split("\n") | .[1:] | map(sub("^  "; "")) | join("\n"))
    else ">>> message from agent \(.from)\n\(.body)" end;

def parent_message:
  ">>> message from the parent session\n"
    + sub("^The coordinator sent a message while you were working:\n"; "");

def message($kind; $sender):
  if $kind == "task-notification" then notification
  elif $kind == "peer" then agent_message
  elif $kind == "coordinator" then parent_message
  else ">>> \($sender)\n\(.)" end;

# Parallel tool calls branch the parentUuid tree, so the parent chain alone
# misses sibling calls and results; they are rejoined by message and tool_use ID.
def active_uuids:
  map(select(.uuid)) as $e
  | INDEX($e[]; .uuid) as $by
  | {id: ($e | last | .uuid), on: {}}
  | until(.id == null or .on[.id]; .on[.id] = true | .id = ($by[.id] | .parentUuid // .logicalParentUuid))
  | .on as $chain
  | INDEX($e[] | select($chain[.uuid] and .type == "assistant") | .message.id | strings; .) as $replies
  | [$e[] | select($chain[.uuid] or (.type == "assistant" and $replies[.message.id // ""] != null))] as $turns
  | INDEX($turns[].message.content | arrays | .[] | select(.type == "tool_use") | .id; .) as $calls
  | INDEX(
      $turns[],
      ($e[] | select(.message.content | arrays | any(.[]; .type == "tool_result" and $calls[.tool_use_id] != null)));
      .uuid
    );

active_uuids as $active
| .[]
| (if .isSidechain then "parent session" else "user" end) as $sender
| (.uuid == null or $active[.uuid] != null) as $current
| (
  if .type == "user" and .isCompactSummary then
    ">>> compaction summary\n\(.message.content | text)"
  elif .type == "user" and .isMeta and .origin == null then
    empty
  elif .type == "user" and (.message.content | type) == "string" then
    .origin.kind as $kind | .message.content | message($kind; $sender)
  elif .type == "user" then
    ((.toolUseResult | objects | .agentId // empty | " (subagent \(.))") // "") as $subagent
    | .message.content[]
    | if .type == "tool_result" then
        ">>> tool result\($subagent)\n\(.content | text | cap(4000))"
      elif .type == "text" then ">>> \($sender)\n\(.text)"
      else empty end
  elif .type == "attachment" and .attachment.type == "queued_command" then
    .attachment
    | (if .commandMode == "task-notification" then .commandMode else .origin.kind end) as $kind
    | .prompt | text | message($kind; $sender)
  elif .type == "assistant" then
    .message.content[]
    | if .type == "text" then ">>> assistant\n\(.text)"
      elif .type == "tool_use" then ">>> tool call: \(.name)\n\(.input | tojson | cap(4000))"
      else empty end
  else empty end
)
| if $current then . else sub("^>>> "; ">>> rewound ") end
| gsub("\u0000"; "") + "\n"
