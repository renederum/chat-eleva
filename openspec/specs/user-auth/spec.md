# User Authentication

## Purpose
Allow users to authenticate via XMPP SASL (port 5222) using ejabberd credentials, and provide navigation between login and registration pages.

## Requirements

### Requirement: User can log in with username and password
The system SHALL authenticate users via XMPP SASL on port 5222 using their ejabberd credentials.

#### Scenario: Successful login with valid credentials
- **WHEN** user enters valid username and password and taps "Log in"
- **THEN** the system connects to the XMPP server, authenticates, and navigates to the home page

#### Scenario: Login failure with wrong password
- **WHEN** user enters an incorrect password
- **THEN** the system shows an error message "Invalid username or password"

#### Scenario: Login failure when server is unreachable
- **WHEN** the XMPP server is not reachable on port 5222
- **THEN** the system shows an error message "Could not connect to server. Is Docker running?"

#### Scenario: Login failure on connection timeout
- **WHEN** the XMPP server does not respond within 10 seconds
- **THEN** the system shows an error message "Connection timed out. Please try again."

### Requirement: Login page has form validation
The login form SHALL validate inputs before submission.

#### Scenario: Empty username shows validation error
- **WHEN** user taps "Log in" with an empty username field
- **THEN** the system shows "Username is required" below the username field

#### Scenario: Empty password shows validation error
- **WHEN** user taps "Log in" with an empty password field
- **THEN** the system shows "Password is required" below the password field

### Requirement: Login page has navigation to registration
The login page SHALL provide a way for new users to reach the registration page.

#### Scenario: User taps "Don't have an account? Register" link
- **WHEN** user taps the registration link on the login page
- **THEN** the system navigates to the registration page

### Requirement: Registration page has navigation to login
The registration page SHALL provide a way for existing users to reach the login page.

#### Scenario: User taps "Already have an account? Log in" link
- **WHEN** user taps the login link on the registration page
- **THEN** the system navigates to the login page
