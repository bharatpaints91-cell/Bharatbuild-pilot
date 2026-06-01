# Product Requirements Document (PRD) - BharatBuild MVP

## Product Overview
A real-time construction site tracking app allowing multiple stakeholders to post updates, photos, and voice notes organized by construction stages.

## User Types & Roles
1. **Business Owner:** Manages the firm/shop, views all leads, manages team.
2. **Site Supervisor:** Daily site operator, posts photos/voice notes.
3. **Vendor:** Specific service provider (e.g., Painter) assigned to specific stages.
4. **Client:** Homeowner with read-only access to approved updates.

## User Stories
- *As a Supervisor,* I want to take a photo of the "Brickwork" and add a voice note so the owner knows we are ready for "Electrical piping."
- *As a Paint Dealer,* I want to see which of my 50 active sites are ready for "Putty/Primer" so I can dispatch sales teams.
- *As a Client,* I want to see my home's progress daily without calling the contractor.

## Functional Requirements
- **Auth:** OTP-based mobile login.
- **Leads:** Create/Edit site leads with client contact sync.
- **Timeline:** Vertical feed of text, image, and voice updates.
- **Stages:** Pre-defined 13-stage workflow (Excavation to Finishing).
- **Notifications:** Real-time push notifications for mentions and stage changes.
- **Media:** Image compression for low-bandwidth environments.

## Non-Functional Requirements
- **Latency:** Real-time updates < 2 seconds.
- **Offline:** Support for "Post now, Sync later" media uploads.
- **Localization:** Support for Hindi and English.
- **Hardware:** Optimized for Android devices with 2GB-4GB RAM.

## MVP Scope
- OTP Login.
- Lead/Site Creation.
- Multi-media Timeline (Photo + Voice).
- Manual Stage Updates.
- Basic Push Notifications.

## Future Scope
- Automated AI site summaries.
- Material requirement predictions.
- Payment reminders for clients.