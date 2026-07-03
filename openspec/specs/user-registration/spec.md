# User Registration

## Purpose

Provide a registration page that allows new users to sign up, validates form input, communicates with the ejabberd admin API to create accounts, manages registration state via AuthBloc, and navigates to the home page on success.

## Requirements

### Requirement: Registration form with validation
The system SHALL provide a registration page with a form containing the following validated fields: username and password. The form SHALL display inline validation errors per field.

#### Scenario: All fields valid
- **WHEN** the user enters valid data in all registration fields and taps Submit
- **THEN** the form SHALL submit the data to the backend and show a loading indicator

#### Scenario: Required field is empty
- **WHEN** the user taps Submit with one or more empty required fields
- **THEN** the form SHALL show inline error messages indicating which fields are required and SHALL NOT submit

#### Scenario: Password too short
- **WHEN** the user enters a password shorter than 8 characters and taps Submit
- **THEN** the form SHALL show a "Password must be at least 8 characters" error on the password field and SHALL NOT submit

### Requirement: Ejabberd admin API registration call
The system SHALL call the ejabberd admin REST API (POST http://localhost:5280/api/register) with admin Basic auth when the form is submitted with valid data. The payload SHALL be `{"user": "<username>", "host": "localhost", "password": "<password>"}`. The `UserEntity` SHALL derive `id` as `username@localhost` (full JID), `email` as `username@localhost`, and `displayName` as `username`.

#### Scenario: Successful registration
- **WHEN** the ejabberd API returns HTTP 200 with `{"user": "<username>", "host": "localhost"}`
- **THEN** the system SHALL construct a UserEntity with id=`username@localhost`, set registration state to success, and navigate to the home page

#### Scenario: Backend validation error
- **WHEN** the API returns HTTP 409 with a JSON body containing an error key (e.g., `{"error": "User already exists"}`)
- **THEN** the system SHALL display the error message on the relevant form field and remain on the registration page

#### Scenario: Network error
- **WHEN** the API is unreachable or returns a non-2xx status unrelated to validation
- **THEN** the system SHALL show a generic error toast/banner "Registration failed. Please try again."

#### Scenario: Timeout
- **WHEN** the API does not respond within 15 seconds
- **THEN** the system SHALL show a timeout error message and re-enable the form

### Requirement: AuthBloc state management
The system SHALL use an AuthBloc with BLoC pattern to manage registration state. The bloc SHALL expose states: AuthInitial, AuthLoading, AuthSuccess (with user data and token), and AuthFailure (with error message).

#### Scenario: Initial state
- **WHEN** the registration page is first displayed
- **THEN** the AuthBloc SHALL emit AuthInitial state

#### Scenario: Form submission
- **WHEN** the user taps Submit with valid data
- **THEN** the AuthBloc SHALL emit AuthLoading state, then emit either AuthSuccess or AuthFailure based on the API response

### Requirement: Navigation after registration
The system SHALL navigate from the registration page to a home page upon successful registration using GoRouter.

#### Scenario: Navigate to home on success
- **WHEN** AuthBloc emits AuthSuccess
- **THEN** GoRouter SHALL navigate to the `/home` route, replacing the registration page in the stack

### Requirement: Loading and disabled state during submission
The system SHALL disable the Submit button and show a loading spinner while the registration request is in progress.

#### Scenario: Submit button disabled during loading
- **WHEN** AuthBloc emits AuthLoading state
- **THEN** the Submit button SHALL be disabled and a CircularProgressIndicator SHALL replace the button text
