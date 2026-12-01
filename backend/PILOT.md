# KINETRA ONE — Marketplace pilot v0.2

## Deployment gate
Use a dedicated Supabase project only after the owner selects the organization and accepts any cost. The schema-draft.sql file is a design artifact, not a deployed or verified migration. Never put service-role keys, passwords, or personal data into this public repository. Use the publishable client key and authenticated sessions, with email verification. Do not include sample users in the real marketplace.

## Acceptance tests (before public registration)
- Unauthenticated clients cannot read or write any of the five tables.
- A verified user can publish and edit their own profile and job only; invisible profiles cannot be read by another user.
- A second user can apply to an open job once; cannot apply to their own job, impersonate another user, or apply to a closed job.
- The job owner and applicant can read their application and send messages within it. A third user cannot read or send messages in that thread.
- Reports can be submitted by authenticated users and cannot be read by other clients.
- Account deletion and data retention behavior verified; add user blocking, moderation controls, rate limits, terms, privacy notice and abuse reporting workflow before public launch.
- Test grants, RLS, security advisors and live authentication on the dedicated backend. Test on two Android devices.
- Keep the original demo local until backend tests pass; use a new release version for the online APK. Set up stable release signing before distributing updates.

## Pilot: Maldonado and Punta del Este
Start with cleaning, gardening, painting, construction and general maintenance. Recruit both sides: 20 willing professionals and 10 genuine customer requests (with consent). No fake jobs, unsolicited mass messaging, or paid acquisition before validation.
- Invite professionals personally and offer free profile setup.
- Ask local property managers and businesses to post real requests.
- Invite customers after the initial supply is available.
- Track weekly: completed profiles, genuine open requests, applications, conversations, confirmed hires, repeat use, reports.
- First milestone: five real connections, then expand to 100 active members.
- Free pilot. No charges for finding work. Founders program benefits remain proposals until approved.

The online interface, auth integration, admin moderation and end-to-end tests remain pending.
