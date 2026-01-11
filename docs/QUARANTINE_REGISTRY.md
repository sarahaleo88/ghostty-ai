# Quarantine Registry

**Version:** 1.0.0  
**Last Updated:** 2026-01-11  
**Maintained by:** Team Alpha

---

## Purpose

This registry tracks code modules that have been quarantined during the ghostty-m2 platform slimming process. Quarantined code is isolated but not immediately deleted, allowing for review and potential recovery if needed.

---

## Active Quarantine Items

| ID | Module | Reason | Registered | Review Date | Status |
|----|--------|--------|------------|-------------|--------|
| Q001 | - | - | - | - | Empty |

---

## Status Definitions

| Status | Description |
|--------|-------------|
| **ACTIVE** | Currently quarantined, awaiting review |
| **RESOLVED** | Decision made (deleted or retained) |
| **EXPIRED** | Past review date, requires escalation |

---

## Review Process

1. **Weekly Review** - Every Friday, check all ACTIVE entries
2. **Expiration Check** - Entries past review date marked EXPIRED
3. **Wave Processing** - EXPIRED entries must be resolved in next Wave
4. **Documentation** - All decisions must be documented with rationale

---

## Adding New Entries

When quarantining code, add an entry with:
- **ID**: Sequential identifier (Q001, Q002, etc.)
- **Module**: Path or component name
- **Reason**: Why quarantined (platform removal, unused, etc.)
- **Registered**: Date quarantined
- **Review Date**: When to review (typically +2 weeks)
- **Status**: Initially ACTIVE

---

## Resolved Items Archive

| ID | Module | Resolution | Resolved Date | Resolved By |
|----|--------|------------|---------------|-------------|
| - | - | - | - | - |

---

## Notes

- This registry is maintained by Team Alpha
- Teams Beta and Gamma may add entries during platform slimming
- All deletions of quarantined code require Alpha approval
- Never-Touch zones (src/terminal/, src/termio/, etc.) cannot be quarantined

---

*Quarantine Registry - ghostty-m2 Platform Slimming*

