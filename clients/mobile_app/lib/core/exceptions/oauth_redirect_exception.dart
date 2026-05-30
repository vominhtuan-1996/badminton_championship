/// Thrown when a web OAuth flow redirects the browser.
/// Not a real error — the session will arrive via onAuthStateChange.
class OAuthRedirectException implements Exception {
  const OAuthRedirectException();
}
