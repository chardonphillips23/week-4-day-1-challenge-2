# Week 4 Day 1 Challenge 2: AWS RDS

Create a MySQL database on Amazon RDS, connect to it and run SQL, then do the two hands-on tasks:
**create a snapshot** and **restore from the snapshot**. The brief is in [`challenge-2-aws-rds.md`](challenge-2-aws-rds.md).

## What's in this repo

| Path | What it is |
|---|---|
| [`sql/01-setup.sql`](sql/01-setup.sql) | Create database `w4d1` and table `users`, then insert, update, delete and query |
| [`sql/02-after-snapshot.sql`](sql/02-after-snapshot.sql) | Adds Grace Hopper to the original **after** the snapshot (she shouldn't be in the restored copy) |
| [`sql/03-verify-restore.sql`](sql/03-verify-restore.sql) | Lists the users on either instance |
| [`mysql.sh`](mysql.sh) | Connects with the `mysql:8.4` Docker image; reads the password from Secrets Manager at run time |
| [`evidence/rds_cli_log.txt`](evidence/rds_cli_log.txt) | Every AWS CLI command, with output |
| [`evidence/01-database-operations.txt`](evidence/01-database-operations.txt) | SQL results from `chardon-rds` |
| [`evidence/02-after-snapshot-original.txt`](evidence/02-after-snapshot-original.txt) | Original after the snapshot, with Grace added |
| [`evidence/03-restored-vs-original.txt`](evidence/03-restored-vs-original.txt) | Restored copy compared with the original |
| [`SCREENSHOTS.md`](SCREENSHOTS.md) | Where to take each console screenshot |
| [`screenshots/`](screenshots/) | Console screenshots |

## RDS instance creation

| Setting | Brief | What I used |
|---|---|---|
| Security group | `MySQLSG`, TCP 3306 from 0.0.0.0 | `chardon-MySQLSG` (`sg-0b62767b4c236dbab`), TCP 3306 from **my network's /24 only** |
| Engine / version | MySQL, latest | MySQL Community **8.4.11** (current default) |
| Identifier | ChandraRDS | `chardon-rds` (a classmate already uses `chandrards-…` in this shared account) |
| Master username | chandra | `chardon` |
| Master password | Typed into the brief | **Managed by RDS in AWS Secrets Manager.** It is never typed, printed or committed |
| Instance class | db.t2.micro | **db.t3.micro** (MySQL 8.4 doesn't support t2; t3.micro is the free-tier class) |
| Storage | SSD, 20 GiB, autoscaling off | gp2 SSD, 20 GiB, autoscaling off |
| VPC / access | Default VPC | Default VPC `vpc-087ca062ead18dc4c`, publicly accessible |
| Region | | us-east-1 (us-east-1b) |

Endpoint: `chardon-rds.chzveui56egk.us-east-1.rds.amazonaws.com:3306`

### Why I changed the security settings

- **Password:** the brief's password is published in the course repo, so anyone could read it. With
  `--manage-master-user-password`, RDS generates a password, stores it in Secrets Manager and can rotate it.
  `mysql.sh` reads it into `MYSQL_PWD` only for the one command.
- **Inbound rule:** `0.0.0.0/0` on 3306 exposes the database to the whole internet. My public IP changes
  within one `/24` range (VPN pool), so I allowed that `/24` instead of a single `/32`.

## Connecting and database operations

```bash
./mysql.sh chardon-rds sql/01-setup.sql
```

Result on `chardon-rds` (MySQL 8.4.11, database `w4d1`): insert 5 users, change Alice's age to 30, delete Eve, add Frank.

```text
| id | name          | email             | age  |
|  1 | Alice Johnson | alice@example.com |   30 |
|  2 | Bob Smith     | bob@example.com   |   34 |
|  3 | Carol Davis   | carol@example.com |   22 |
|  4 | David Wilson  | david@example.com |   31 |
|  6 | Frank Miller  | frank@example.com |   45 |
user_count 5, avg_age 32.4
```

## Hands-on 1: Create a snapshot

```bash
aws rds create-db-snapshot --db-instance-identifier chardon-rds --db-snapshot-identifier chardon-rds-snapshot-1
```

`chardon-rds-snapshot-1`: manual, **available**, MySQL 8.4.11, 20 GiB, created 2026-12-14 21:56 UTC.

After the snapshot I added **Grace Hopper** to the original, so it had 6 users. A correct restore should
**not** include her.

## Hands-on 2: Restore from the snapshot

```bash
aws rds restore-db-instance-from-db-snapshot --db-instance-identifier chardon-rds-restored \
  --db-snapshot-identifier chardon-rds-snapshot-1 --db-instance-class db.t3.micro \
  --vpc-security-group-ids sg-0b62767b4c236dbab --publicly-accessible --no-multi-az
```

The RDS event log shows "Restored from snapshot chardon-rds-snapshot-1" at 22:02 UTC. The restored copy is a **new instance**
with its own endpoint (`chardon-rds-restored.chzveui56egk.us-east-1.rds.amazonaws.com`) and a different host (`ip-10-1-1-222` vs `ip-10-1-1-96`).

| | `chardon-rds` (original) | `chardon-rds-restored` |
|---|---|---|
| Users | 6 | **5** |
| Grace Hopper (added after the snapshot) | ✅ present | ❌ absent |
| Alice's age update and Frank (before the snapshot) | ✅ | ✅ |

**Conclusion:** the snapshot is a point-in-time copy. The restore brought back exactly the data that existed
at 21:56 UTC, and nothing written afterwards.

## What I learned

- RDS is a service that manages databases (patching, backups, provisioning), not a database itself.
- Restoring a snapshot never overwrites the original. It always creates a new instance with a new endpoint,
  so apps must be pointed at the new endpoint.
- The restored instance keeps the master user from the snapshot, so the same credentials work on it.
- Manual snapshots are kept until you delete them, even after the instance is deleted. Automated backups are not.
- Docker is handy as a client: `mysql:8.4` let me connect without installing MySQL on my Mac.

## Cleanup

Run after screenshots are done:

```bash
aws rds delete-db-instance --db-instance-identifier chardon-rds-restored --skip-final-snapshot
aws rds delete-db-instance --db-instance-identifier chardon-rds --skip-final-snapshot --delete-automated-backups
aws rds wait db-instance-deleted --db-instance-identifier chardon-rds
aws rds delete-db-snapshot --db-snapshot-identifier chardon-rds-snapshot-1
aws ec2 delete-security-group --group-id sg-0b62767b4c236dbab
```

The Secrets Manager secret is deleted automatically along with `chardon-rds`.
