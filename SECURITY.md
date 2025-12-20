# Security Policy

## Supported Versions

We actively support security updates for the following versions:

| Version | Supported          |
| ------- | ------------------ |
| Latest  | :white_check_mark: |
| < Latest| :x:                |

## Reporting a Vulnerability

We take security vulnerabilities seriously. If you discover a security vulnerability in weemz, please report it responsibly.

### How to Report

1. **DO NOT** create a public GitHub issue for security vulnerabilities
2. Email security details to: [security@vscodium.com]
3. Include the following information:
   - Description of the vulnerability
   - Steps to reproduce
   - Potential impact
   - Suggested fix (if available)

### Response Timeline

- **Initial Response**: Within 48 hours
- **Status Update**: Within 7 days
- **Fix Timeline**: Critical issues within 30 days, others within 90 days

### Security Measures

This project implements:

- Automated vulnerability scanning
- Dependency security monitoring  
- Secure build practices
- Input validation and sanitization
- Regular security audits

### Security Best Practices

When contributing:

- Run `npm run security-audit` before submitting PRs
- Follow secure coding practices
- Validate all inputs
- Use latest dependency versions
- Never commit secrets or credentials

## Security Contact

For security-related questions: security@vscodium.com