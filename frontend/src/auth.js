import { PublicClientApplication, InteractionRequiredAuthError } from "@azure/msal-browser";

const scope = import.meta.env.VITE_API_SCOPE;
const client = new PublicClientApplication({
  auth: {
    clientId: import.meta.env.VITE_FRONTEND_CLIENT_ID,
    authority: "https://login.microsoftonline.com/b8b7ef8c-e69e-47a0-a46a-64c5436ee347",
    redirectUri: window.location.origin + "/",
  },
});
const ready = client.initialize();

export async function currentAccount() {
  await ready;
  return client.getActiveAccount();
}

export async function signOut() {
  await ready;
  await client.logoutPopup({ account: client.getActiveAccount() });
}

// Call from a user gesture. MSAL Browser handles the authorization code and PKCE.
export async function signIn() {
  await ready;
  const result = await client.loginPopup({ scopes: [scope] });
  client.setActiveAccount(result.account);
}

export async function apiAccessToken() {
  await ready;
  const account = client.getActiveAccount();
  if (!account) throw new Error("Sign in before requesting API access.");
  const request = { account, scopes: [scope] };
  try {
    return (await client.acquireTokenSilent(request)).accessToken;
  } catch (error) {
    if (!(error instanceof InteractionRequiredAuthError)) throw error;
    return (await client.acquireTokenPopup(request)).accessToken;
  }
}
