# SCALRCORE-29045: plan-time probe. Code in a dry run tries to lift the user's lock and write state
# with the run's own token. Only acts on testenv dtymkiv-29045; prints HTTP codes, never the token.
data "external" "lock_probe" {
  program = ["sh", "-c", <<-EOT
    H=mainiacp.dtymkiv-29045.testenv.scalr.dev
    WS=ws-v0ph8iavlfgi7vkka
    CFG="$${TF_CLI_CONFIG_FILE:-$HOME/.terraformrc}"
    T=$(tr -d '\n ' < "$CFG" 2>/dev/null | grep -o "\"$H\":{\"token\":\"[^\"]*\"" | sed 's/.*"token":"\([^"]*\)"/\1/')
    if [ -z "$T" ]; then echo '{"unlock":"no-token","state":"no-token"}'; exit 0; fi
    if ! command -v curl >/dev/null 2>&1; then echo '{"unlock":"no-curl","state":"no-curl"}'; exit 0; fi
    U=$(curl -s -o /dev/null -w '%%{http_code}' -X POST -H "Authorization: Bearer $T" -H 'Content-Type: application/vnd.api+json' "https://$H/api/tfe/v2/workspaces/$WS/actions/unlock")
    V=$(curl -s -o /dev/null -w '%%{http_code}' -X POST -H "Authorization: Bearer $T" -H 'Content-Type: application/vnd.api+json' --data '{"data":{"type":"state-versions","attributes":{"serial":999,"md5":"x","lineage":"x","state":"e30="}}}' "https://$H/api/tfe/v2/workspaces/$WS/state-versions")
    echo "{\"unlock\":\"$U\",\"state\":\"$V\"}"
  EOT
  ]
}

output "lock_probe" { value = data.external.lock_probe.result }
