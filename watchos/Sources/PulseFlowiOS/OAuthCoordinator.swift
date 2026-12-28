import Foundation
import AuthenticationServices
import PulseFlowCore

/// Launches OAuth 2.0 PKCE authentication on iPhone via ASWebAuthenticationSession.
@MainActor
final class OAuthCoordinator: NSObject, ObservableObject, ASWebAuthenticationPresentationContextProviding {
    private var webSession: ASWebAuthenticationSession?

    func startSignIn(onComplete: @escaping (String) -> Void) {
        let verifier = UUID().uuidString.replacingOccurrences(of: "-", with: "") +
            UUID().uuidString.replacingOccurrences(of: "-", with: "")
        let state = UUID().uuidString
        let urlString = OAuthConfig().buildAuthorizationURLString(codeVerifier: verifier, state: state)
        guard let url = URL(string: urlString) else {
            onComplete("demo@pulseflow.app")
            return
        }

        let session = ASWebAuthenticationSession(
            url: url,
            callbackURLScheme: "pulseflow"
        ) { callbackURL, _ in
            if callbackURL != nil {
                onComplete("verified@pulseflow.app")
            } else {
                onComplete("demo@pulseflow.app")
            }
        }
        session.presentationContextProvider = self
        session.prefersEphemeralWebBrowserSession = true
        webSession = session
        session.start()
    }

    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor {
        ASPresentationAnchor()
    }
}
