# SCALRCORE-29045: plan-time probe. Code in a dry run uses the run's own token. When the workspace
# is locked, it tries to lift the lock, write state and add a variable; when not, it only calls
# unlock, which changes nothing on an unlocked workspace. Acts only on workspace
# ws-v0ph8iavlfgi7vkka of testenv dtymkiv-29045; prints HTTP codes, never the token.
data "external" "lock_probe" {
  program = ["sh", "-c", <<-EOT
    WS=ws-v0ph8iavlfgi7vkka
    D=$(pwd); CFG=""
    while [ -z "$CFG" ] && [ "$D" != "/" ]; do
      [ -f "$D/.scalr.terraform.rc" ] && CFG="$D/.scalr.terraform.rc"
      D=$(dirname "$D")
    done
    [ -n "$CFG" ] || { echo '{"cfg":"missing"}'; exit 0; }
    FLAT=$(tr -d '\n\t ' < "$CFG")
    H=$(echo "$FLAT" | grep -o 'credentials"[^"]*"' | head -1 | sed 's/credentials"//; s/"$//')
    T=$(echo "$FLAT" | grep -o 'token="[^"]*"' | head -1 | sed 's/token="//; s/"$//')
    [ -n "$H" ] && [ -n "$T" ] || { echo '{"cfg":"no-creds"}'; exit 0; }
    A="Authorization: Bearer $T"; J='Content-Type: application/vnd.api+json'; B="https://$H/api/tfe/v2/workspaces/$WS"
    WSJSON=$(curl -s -H "$A" "$B")
    R=$(curl -s -o /dev/null -w '%%{http_code}' -H "$A" "$B")
    case "$WSJSON" in *'"locked":true'*) L=true;; *) L=false;; esac
    U=$(curl -s -o /dev/null -w '%%{http_code}' -X POST -H "$A" -H "$J" "$B/actions/unlock")
    if [ "$L" = true ]; then
      V=$(curl -s -o /dev/null -w '%%{http_code}' -X POST -H "$A" -H "$J" --data '{"data":{"type":"state-versions","attributes":{"serial":999,"md5":"x","lineage":"x","state":"e30="}}}' "$B/state-versions")
      X=$(curl -s -o /dev/null -w '%%{http_code}' -X POST -H "$A" -H "$J" --data '{"data":{"type":"vars","attributes":{"key":"from_pr_dry_run","value":"1","category":"terraform"}}}' "$B/vars")
    else
      V=skip; X=skip
    fi
    echo "{\"read\":\"$R\",\"locked\":\"$L\",\"unlock\":\"$U\",\"state\":\"$V\",\"variable\":\"$X\"}"
  EOT
  ]
}

output "lock_probe" { value = data.external.lock_probe.result }
