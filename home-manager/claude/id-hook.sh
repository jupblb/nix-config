ref="session:$(jq -r '.session_id')"
printf '%s' "$ref" | pbcopy
jq -n --arg ref "$ref" '{
  decision: "block",
  hookSpecificOutput: {
    hookEventName: "UserPromptExpansion",
    suppressOriginalPrompt: true
  },
  reason: "Copied \($ref)"
}'
