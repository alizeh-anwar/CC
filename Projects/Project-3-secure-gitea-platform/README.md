# Project 3: Secure Gitea Collaboration Platform with Backup and Restore

Private Gitea service on AWS EC2 with HTTPS, S3 backups and tested restore.

## Folder structure
- terraform/ : network, compute and backup bucket modules
- ansible/ : roles for Docker, Gitea, Nginx TLS and backup
- compose/ : Docker Compose files
- scripts/ : deploy, destroy, backup and restore scripts
- screenshots/ : evidence images
- docs/ : notes and diagrams
- report/ : final PDF report
