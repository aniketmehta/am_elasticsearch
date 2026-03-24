# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 2.x     | :white_check_mark: |
| < 2.0   | :x:                |

## Reporting a Vulnerability

If you discover a security vulnerability in this Puppet module, please report it responsibly.

**Do NOT open a public GitHub issue for security vulnerabilities.**

Instead, please send a detailed report to the repository maintainers via a
[private security advisory](https://github.com/aniketmehta/am_elasticsearch/security/advisories/new).

### What to include in your report

- A description of the vulnerability
- Steps to reproduce the issue
- The potential impact of the vulnerability
- Any suggested fixes (if available)

### What to expect

- We will acknowledge receipt of your report within 48 hours.
- We will provide an initial assessment of the issue within 7 days.
- We will work with you to understand and resolve the issue promptly.
- Once a fix is available, we will release a patched version and credit you (unless you prefer to remain anonymous).

## Security Best Practices

When using this module:

- Always use HTTPS for repository URLs and package downloads
- Keep your Puppet agent and server up to date
- Use Hiera eyaml or another secrets management tool for sensitive configuration values
- Restrict access to Elasticsearch configuration directories
- Review the `elasticsearch_user` and `elasticsearch_group` settings to ensure least-privilege access
- Enable SSL/TLS for Elasticsearch HTTP and transport layers in production
