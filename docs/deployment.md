# Deployment

Placeholder for verified server configuration and deployment instructions.

## Optional: Continue with LinkedIn

The button stays hidden until these steps are done. Email and password login works without them.

1. Sign in at the [LinkedIn Developer Portal](https://www.linkedin.com/developers/apps) and create an app. LinkedIn asks you to associate it with a LinkedIn Page.
2. On the app's **Products** tab, add **Sign In with LinkedIn using OpenID Connect**.
3. On the **Auth** tab, add this Redirect URL. It must be `https` and match exactly:
   `https://robertnicholson.info/cs174/team9/public/actions/linkedin-callback.php`
4. Copy the **Client ID** and **Primary Client Secret** into the server's `app/config/config.local.php`:

   ```php
   'linkedin' => [
       'client_id' => '…',
       'client_secret' => '…',
       'redirect_uri' => 'https://robertnicholson.info/cs174/team9/public/actions/linkedin-callback.php',
   ],
   ```

   Never commit the client secret or paste it into chat or documents.
5. Run `database/migrations/002_add_linkedin_login.sql` once on the server database, after `001_add_profile_photo.sql`.
6. The server's PHP needs the `curl` extension. Without it, the button stays hidden.

LinkedIn requires `https` redirect URLs, so test the real flow on the server rather than on `localhost`.
