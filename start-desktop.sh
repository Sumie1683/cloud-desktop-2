#!/bin/bash
echo "[$(date +%H:%M:%S)] boot-start" >> /tmp/desktop-boot.log
export WEBKIT_DISABLE_SANDBOX_THIS_IS_DANGEROUS=1
export LANG=zh_CN.UTF-8
if [ -n "$GITHUB_TOKEN" ] && [ -n "$CODESPACE_NAME" ]; then
  sudo mkdir -p /etc/cloudpc
  printf 'CODESPACE_NAME=%s\nGH_TOKEN=%s\n' "$CODESPACE_NAME" "$GITHUB_TOKEN" | sudo tee /etc/cloudpc/env >/dev/null
  sudo chmod 644 /etc/cloudpc/env
fi
. /etc/cloudpc/env 2>/dev/null
if [ -n "$GH_TOKEN" ] && [ -n "$CODESPACE_NAME" ]; then
  curl -s -X PATCH -o /dev/null -H "Authorization: Bearer $GH_TOKEN" -H "Accept: application/vnd.github+json" -d '{"visibility":"public"}' "https://api.github.com/user/codespaces/$CODESPACE_NAME/ports/6080"
fi
sudo rm -f /var/run/xdm.pid
if ! pgrep -x Xvnc >/dev/null 2>&1; then
  sudo mkdir -p /var/lib/xdm/authdir/authfiles
  nohup sudo /usr/bin/xdm >/tmp/xdm-out.log 2>&1 &
  sleep 8
fi
if ! ss -lnt 2>/dev/null | grep -q ':6080'; then
  nohup websockify --web=/usr/share/novnc 6080 localhost:5901 >/tmp/ws.log 2>&1 &
  sleep 2
fi
GH_TOKEN=$GH_TOKEN gh codespace ports visibility 6080:public -c "$CODESPACE_NAME" >/dev/null 2>&1 || true
echo desktop-ready