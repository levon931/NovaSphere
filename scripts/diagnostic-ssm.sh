#!/usr/bin/env bash
set -euo pipefail
export AWS_REGION=us-east-1
case "${1:-}" in dev|prod) ;; *) echo 'Préciser dev ou prod.' >&2; exit 1 ;; esac
group_query="sort_by(AutoScalingGroups[?AutoScalingGroupName=='nova-$1' || starts_with(AutoScalingGroupName, 'nova-$1-')], &CreatedTime)[-1].Instances[?LifecycleState=='InService'].InstanceId | [0]"
instance=$(aws autoscaling describe-auto-scaling-groups --query "$group_query" --output text)
test -n "$instance" && test "$instance" != None || { echo 'Aucune instance en service'; exit 1; }
id=$(aws ssm send-command --instance-ids "$instance" --document-name AWS-RunShellScript \
  --parameters '{"commands": ["set -e", "systemctl is-active httpd", "curl -fsS http://localhost/ | grep -F \"Secret chargé : oui\" >/dev/null", "echo Service_et_lecture_valides"]}' \
  --query Command.CommandId --output text)
rc=0
aws ssm wait command-executed --command-id "$id" --instance-id "$instance" || rc=$?
aws ssm get-command-invocation --command-id "$id" --instance-id "$instance" --query '[Status,StandardOutputContent,StandardErrorContent]' --output json
exit "$rc"
