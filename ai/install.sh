#!/bin/bash
# Installs Local AI into ~/LocalAI and starts it. After this, type "localai" in Terminal to start it again.
set -e
D="$HOME/LocalAI"
U="https://raw.githubusercontent.com/ilikeart429-eng/linux-computer/main/ai"
mkdir -p "$D"
curl -fsSL "$U/index.html" -o "$D/index.html"
curl -fsSL "$U/server.pl" -o "$D/server.pl"
chmod +x "$D/server.pl"
for rc in "$HOME/.zshrc" "$HOME/.bash_profile"; do
  [ "$rc" = "$HOME/.bash_profile" ] && [ ! -f "$rc" ] && continue
  grep -q "alias localai=" "$rc" 2>/dev/null || echo "alias localai='perl \"\$HOME/LocalAI/server.pl\"'" >> "$rc"
done
echo "Installed in $D. Next time, open a new Terminal window and type: localai"
exec perl "$D/server.pl"
