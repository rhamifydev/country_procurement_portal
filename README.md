# County Procurement Portal

A Next.js + Supabase starter for a private vendor procurement portal.

## Included
- Email/password vendor registration and login
- Email confirmation support through Supabase Auth
- Vendor accounts default to `pending`; access requires administrator approval
- Approved vendor dashboard and opportunity listings
- Opportunity detail pages with solicitation metadata and document links
- Admin dashboard for posting/deleting opportunities and approving/suspending vendors
- Supabase Row Level Security policies

## Requirements
- Node.js 20+
- A Supabase project

## Setup
1. Create a Supabase project at https://supabase.com.
2. In Supabase SQL Editor, run `supabase/schema.sql`.
3. Copy `.env.example` to `.env.local`.
4. Add your Supabase Project URL and anon/public key to `.env.local`.
5. Install dependencies and start the app:

   ```bash
   npm install
   npm run dev
   ```

6. Open http://localhost:3000/register and create your administrator account.
7. Confirm your email if email confirmation is enabled.
8. In Supabase SQL Editor, promote your account:

   ```sql
   update public.profiles
   set role = 'admin', status = 'approved'
   where email = 'YOUR_ADMIN_EMAIL';
   ```

9. Sign out and sign back in. Open `/admin` to manage the portal.

## Important production checklist
- Configure Supabase Auth email templates, redirect URLs, and SMTP.
- Use a custom domain and HTTPS.
- Set up private object storage for solicitation attachments; do not rely on public file URLs for sensitive bid materials.
- Add audit logging, backups, rate limiting, CAPTCHA, and administrator MFA before public launch.
- Review county procurement rules, accessibility requirements, records retention, privacy notices, and legal disclaimers.
- This starter is not an official county system unless the county has authorized and adopted it. Do not use county seals or imply government endorsement without permission.

## Current scope notes
The search box on the opportunities page is a visual placeholder in this starter; filtering, file uploads, saved opportunities, bid submissions, and email notifications are planned extensions. The app requires Supabase configuration to provide real authentication and database persistence; it is not hosted by this source bundle.
