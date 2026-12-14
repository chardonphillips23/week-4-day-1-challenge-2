# AWS RDS

## Student work directory

Complete this challenge in **this folder**
(`challenges/challenge02-project/`) in your fork. Keep this brief here; commit
and push your work (notes, scripts, evidence) alongside it for Day 1.

**Amazon RDS** is an easy to manage relational database service that is designed to be simple to set up, operate and scale on demand. It supports various types of SQL databases, allowing flexibility to meet a range of user needs.

RDS is able to improve usability by lowering the user's administrative burden, as RDS will handle software patching, backups, provisioning, and scheduled maintenance tasks.

As an AWS service, RDS synergizes with other AWS services such as Amazon CloudWatch, CloudFormation and SNS, just to name a few.

## RDS Challenge

This challenge will guide you in creating a Relation Database Service(RDS) in AWS console and connecting and working with the database.

# Outline

- RDS introduction
- RDS instance creation
- Connecting to RDS instance
- Database operations

# RDS introduction

RDS is a web service that makes it easier to set up, operate, and scale a relational database in the cloud. It provides cost-efficient, resizable capacity in an industry-standard relational database and manages common database administration tasks.

## DB engines

A DB engine is the specific relational database software that runs on your DB instance. Amazon RDS currently supports the following engines:

- MySQL
- MariaDB
- PostgreSQL
- Oracle
- Microsoft SQL Server

DB engines

Each DB engine has its own supported features, and each version of a DB engine may include specific features. Additionally, each DB engine has a set of parameters in a DB parameter group that controls the behavior of the databases that it manages.

**RDS is not a database, it’s a service that manages databases.**

## DB instance storage

Amazon EBS provides durable, block-level storage volumes that you can attach to a running instance. DB instance storage comes in the following types:

- General Purpose (SSD)
- Provisioned IOPS (PIOPS)
- Magnetic

The storage types differ in performance characteristics and price. You can change your storage performance and cost to the needs of your database.

## The Benefits of RDS

AWS RDS brings a lot of benefits to customer-managed databases. Some of these benefits are those inherent to the cloud and some more are dependent on the DB engines being used for RDS.

The Benefits of RDS

# RDS instance creation

- Create a security group with your-ip/public-ip access to port 3306.
  ```bash
  Name: MySQLSG
  Inbound: TCP 3306 from 0.0.0.0
  ```
- Create a RDS instance with default options.

  ```bash
  Engine- MySQL
  Version- choose latest
  Tier- Free
  Name- ChandraRDS
  Master username- chandra
  Master Password- Ksd@8_oif84jKd
  Burstable classes- db.t2.micro
  Storage type- ssd
  Storage size- default 20GiB
  Storage autoscaling- unchecked
  VPC- Default
  DB Authentication: Password authentication
  Additional configuration- No

  ```

**Hands on challenge**

1. Creating a snapshot
2. Restoring from a snapshot

> [Day Overview](../../README.md)

## Deliverables

Your pull request should have:

- The artifacts this brief calls for (code, configuration, tests, and documentation) under `challenges/challenge02-project/` on your working branch.

Provide documentation with proof of the following: any AWS console work, running containers, deployed endpoints, or other infrastructure that cannot be represented as plain repository files alone—include evidence your instructor can review (screenshots, logs, or clear verification steps).
