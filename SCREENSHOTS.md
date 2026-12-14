# Screenshot guide: Week 4 Day 1 Challenge 2 (AWS RDS)

**How:** press `Cmd + Shift + 4`, then `Spacebar`, and click the window. Save each file into [`screenshots/`](screenshots/) with the name below, then push:

```bash
cd ~/Desktop/week-4-day-1-challenge-2 && git add screenshots && git commit -m "Add screenshots" && git push
```

**AWS console region:** **US East (N. Virginia) / us-east-1**. Take all screenshots **before** the cleanup in the README.
**Never** capture the master password. In Secrets Manager, don't click "Retrieve secret value" while taking a screenshot.

| # | File name | Where to go | What must be visible |
|---|---|---|---|
| 1 | `01_security_group.png` | EC2 → **Security Groups** → `chardon-MySQLSG` → **Inbound rules** | MySQL/Aurora **TCP 3306** from your network range (not 0.0.0.0/0) |
| 2 | `02_rds_databases_list.png` | RDS → **Databases** | `chardon-rds` and `chardon-rds-restored`, both **Available**, MySQL Community, db.t3.micro |
| 3 | `03_rds_connectivity.png` | RDS → `chardon-rds` → **Connectivity & security** tab | Endpoint, port **3306**, **Publicly accessible: Yes**, VPC security group `chardon-MySQLSG` |
| 4 | `04_rds_configuration.png` | RDS → `chardon-rds` → **Configuration** tab | Engine version **8.4.11**, db.t3.micro, **20 GiB gp2**, storage autoscaling **disabled**, master username `chardon` |
| 5 | `05_db_operations_terminal.png` | Terminal: `cd ~/Desktop/week-4-day-1-challenge-2 && ./mysql.sh chardon-rds sql/01-setup.sql` | Users table and the count/average query from RDS (run once more if needed; it's safe to rerun) |
| 6 | `06_snapshot_available.png` | RDS → **Snapshots** → **Manual** tab | `chardon-rds-snapshot-1`, status **Available**, source `chardon-rds` |
| 7 | `07_restore_from_snapshot.png` | RDS → `chardon-rds-restored` → **Configuration** tab (or the **Logs & events** tab) | Shows it was restored from snapshot `chardon-rds-snapshot-1` |
| 8 | `08_restored_data_terminal.png` | Terminal: `./mysql.sh chardon-rds-restored sql/03-verify-restore.sql` | 5 users from the snapshot, and **no Grace Hopper** (she was added after the snapshot) |
| 9 | `09_original_has_grace.png` | Terminal: `./mysql.sh chardon-rds sql/03-verify-restore.sql` | The original has 6 users, including Grace Hopper: proof that the snapshot is a point-in-time copy |
| 10 | `10_secrets_manager.png` | Secrets Manager → **Secrets** → the `rds!db-…` secret | Secret exists, managed by RDS (don't reveal the value) |

If `./mysql.sh` can't connect, your VPN or public IP range probably changed. Run this, then try again:

```bash
aws ec2 authorize-security-group-ingress --group-id sg-0b62767b4c236dbab --protocol tcp --port 3306 --cidr "$(curl -s https://checkip.amazonaws.com)/32"
```
