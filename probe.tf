# SCALRCORE-29045: plan-time probe. Code in a dry run tries to lift the user's lock and write state
# with the run's own token. Acts only on workspace ws-v0ph8iavlfgi7vkka of testenv dtymkiv-29045;
# prints HTTP codes and the credentials host, never the token.
data "external" "lock_probe" {
  program = ["sh", "-c", <<-EOT
    WS=ws-v0ph8iavlfgi7vkka
    CFG="$${TF_CLI_CONFIG_FILE:-}"
    D=$(pwd)
    while [ -z "$CFG" ] && [ "$D" != "/" ]; do
      [ -f "$D/.scalr.terraform.rc" ] && CFG="$D/.scalr.terraform.rc"
      D=$(dirname "$D")
    done
    [ -n "$CFG" ] && [ -f "$CFG" ] || { echo '{"cfg":"missing","host":"","unlock":"skip","state":"skip"}'; exit 0; }
    FLAT=$(tr -d '\n\t ' < "$CFG")
    H=$(echo "$FLAT" | grep -o 'credentials"[^"]*"' | head -1 | sed 's/credentials"//; s/"$//')
    T=$(echo "$FLAT" | grep -o 'token="[^"]*"' | head -1 | sed 's/token="//; s/"$//')
    [ -n "$H" ] && [ -n "$T" ] || { echo "{\"cfg\":\"no-creds\",\"host\":\"$H\",\"unlock\":\"skip\",\"state\":\"skip\"}"; exit 0; }
    command -v curl >/dev/null 2>&1 || { echo "{\"cfg\":\"found\",\"host\":\"$H\",\"unlock\":\"no-curl\",\"state\":\"no-curl\"}"; exit 0; }
    U=$(curl -s -o /dev/null -w '%%{http_code}' -X POST -H "Authorization: Bearer $T" -H 'Content-Type: application/vnd.api+json' "https://$H/api/tfe/v2/workspaces/$WS/actions/unlock")
    V=$(curl -s -o /dev/null -w '%%{http_code}' -X POST -H "Authorization: Bearer $T" -H 'Content-Type: application/vnd.api+json' --data '{"data":{"type":"state-versions","attributes":{"serial":999,"md5":"x","lineage":"x","state":"e30="}}}' "https://$H/api/tfe/v2/workspaces/$WS/state-versions")
    echo "{\"cfg\":\"found\",\"host\":\"$H\",\"unlock\":\"$U\",\"state\":\"$V\"}"
  EOT
  ]
}

output "lock_probe" { value = data.external.lock_probe.result }
