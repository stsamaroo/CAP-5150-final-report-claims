// --- Basic entities ---
abstract sig User {}
one sig Admin, Analyst, Guest extends User {}

abstract sig Component {}
one sig Store, Process, TrustedAnalytics, PublicOutput extends Component {}

enum DataType { Sensitive, Public }

sig Data {
  dtype: DataType
}

// Access relation: which user can access which component
sig Access {
  user: User,
  component: Component
}

// Authorized users for Sensitive data
fact AuthorizedUsers {
  // Admin and Analyst are allowed; Guest is unauthorized
  // Do NOT restrict Access here, just define allowed vs not-allowed
  no a: Access | a.user = Guest and a.component = TrustedAnalytics and some d: Data | d.dtype = Sensitive
}

// Confidentiality rule: Guest must NOT reach TrustedAnalytics for Sensitive data
fact ConfidentialityRule {
  all d: Data |
    d.dtype = Sensitive implies
      no a: Access | a.user = Guest and a.component = TrustedAnalytics
}

// Intentionally force a violation
fact ViolationSetup {
  some a: Access | a.user = Guest and a.component = TrustedAnalytics
}

// Ask Alloy to find the violating instance
run {} for 5
