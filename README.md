# PathAtlas · 人生与发展知识库
A Chinese-first personal knowledge workspace: careers, postgraduate and undergraduate fields, industries, profiles, projects and decisions.

## Independent deployment
1. Create a new Supabase project (Free tier). In SQL Editor run `schema.sql` once. Set Authentication to email/password with email confirmation enabled.
2. Register your PathAtlas account and verify your email; initialize the owner allowlist using the commented SQL statement at the end of schema.sql. Use your own verified email in the SQL editor only.
3. In `config.js` set the Supabase project URL and publishable key (or legacy **anon** key). These are public browser credentials; never use service_role, secret keys, database passwords, or personal records in this repository.
4. Deploy from the main branch and repository root using GitHub Pages (free for public repositories), or use Cloudflare Pages with no build command. Configure Supabase Auth Site URL and allowed redirect URL to the exact production site URL including its repository path. Run `newyear.sql` for the optional members-only New Year board.
5. Sign in as owner and use Settings → Add sample records to seed the shared database. Add a friend's email to the invite allowlist, then privately send them the website URL. They register and verify their own email. No automated invitation email is sent by PathAtlas.
6. Test the access controls with two verified accounts and one uninvited account before importing personal data: no anonymous data access, friend cannot read/update owner profile or private entries, friend cannot modify shared entries, owner can explicitly share an eligible entry, revoked friend is denied. Verify reload and updates across devices. Keep email confirmation enabled.

## Privacy and limitations
Private profiles, notes and favorites use per-user row-level security. Only owner can manage the shared library and invite allowlist; private records remain private even from another ordinary site account. Cloud administrators retain database administrative access. Data saves use revision checks to avoid silently overwriting another device's changes. Keep personal backups; do not import sensitive data before testing access rules. Browser session tokens are session-scoped; no private record is persisted to browser localStorage. Initial public code contains generic sample data, not real user profiles.

The New Year board is visible only to verified, invited members. Nicknames and messages are shared with other members; authors can delete their own messages and the owner can moderate. It is separate from private profiles and notes. GitHub Pages does not apply the Cloudflare-specific `_headers` file; the HTML includes a restrictive content security policy and no-referrer meta tag.

## License
MIT.
