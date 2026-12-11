# Vendored app citizenship packages

Copied without source modifications from the local CountClockWise/Vendor packages on December 11, 2026:
AppCitizenshipKit, FeedbackKit, and HelpMenu (appHELP).
HelpMenu pins swift-markdown-ui 2.4.1; AppCitizenshipKit resolves FeedbackKit locally.

The local website source and deployed apps.json roster contain the networkquality slug.
feedback-submit.php derives its allowlist from that roster, and donate.html uses it for
personalization. The app enables the standard shared feedback, tip, and About commands.
No feedback submission or delivery acceptance test was performed.
