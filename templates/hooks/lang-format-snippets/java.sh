#!/usr/bin/env bash
# java.sh — Java format snippet for the auto-format hook
#
# Formatter: google-java-format
#   --replace  : write formatted result back to the original file (in-place)
#
# Install google-java-format:
#   # Download the jar directly:
#   curl -L https://github.com/google/google-java-format/releases/download/v1.25.2/google-java-format-1.25.2-all-deps.jar \
#       -o /usr/local/bin/google-java-format.jar
#   # Create a wrapper script at /usr/local/bin/google-java-format:
#   echo 'java -jar /usr/local/bin/google-java-format.jar "$@"' > /usr/local/bin/google-java-format
#   chmod +x /usr/local/bin/google-java-format
#
#   # or via brew:
#   brew install google-java-format
#
# Assembly note:
#   This snippet is intended to be copied into format-on-edit.sh's format_java()
#   function body, or included via source/eval when assembling a project-specific hook.

format_java() {
    local file="$1"
    if command -v google-java-format &>/dev/null; then
        google-java-format --replace "$file" 2>/dev/null || true
    fi
}