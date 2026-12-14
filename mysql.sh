#!/usr/bin/env bash
# Usage: ./mysql.sh <db-instance-id> [sql-file]
# Connects with the mysql:8.4 Docker image. The master password is managed by RDS in AWS Secrets Manager:
# this script reads it at run time into MYSQL_PWD and never prints or stores it.
set -euo pipefail
ID="$1"; SQL="${2:-}"
HOST=$(aws rds describe-db-instances --db-instance-identifier "$ID" --query 'DBInstances[0].Endpoint.Address' --output text)
SECRET_ARN=$(aws rds describe-db-instances --db-instance-identifier "$ID" --query 'DBInstances[0].MasterUserSecret.SecretArn' --output text)
if [ "$SECRET_ARN" = "None" ]; then  # restored instance: same secret as the source
  SECRET_ARN=$(aws rds describe-db-instances --db-instance-identifier chardon-rds --query 'DBInstances[0].MasterUserSecret.SecretArn' --output text)
fi
export MYSQL_PWD=$(aws secretsmanager get-secret-value --secret-id "$SECRET_ARN" --query SecretString --output text | python3 -c 'import json,sys; print(json.load(sys.stdin)["password"])')
if [ -n "$SQL" ]; then
  docker run --rm -i -e MYSQL_PWD mysql:8.4 mysql -h "$HOST" -u chardon --table < "$SQL"
else
  docker run --rm -it -e MYSQL_PWD mysql:8.4 mysql -h "$HOST" -u chardon
fi
