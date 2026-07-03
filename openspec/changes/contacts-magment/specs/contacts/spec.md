## ADDED Requirements

### Requirement: User can navigate to contacts page from home
The system SHALL provide a floating action button on the home page that navigates to the contacts page.

#### Scenario: Tap FAB navigates to contacts
- **WHEN** user taps the floating action button on the home page
- **THEN** the system navigates to the `/contacts` route

### Requirement: Contacts page shows "New contact" action
The contacts page SHALL display a horizontal action tile at the top with a circle avatar icon and "New contact" label to trigger adding a contact.

#### Scenario: New contact action is visible
- **WHEN** the contacts page loads
- **THEN** the user sees a horizontal row with a circle avatar and "New contact" label

#### Scenario: Tap new contact action opens a modal
- **WHEN** user taps the "New contact" action
- **THEN** the system shows a modal dialog with a text field labeled "Username" and a "Add" button

### Requirement: User can add a contact by username
The system SHALL construct a full JID (`username@domain`) from the entered username and add it to the XMPP roster when the add-contact modal is confirmed.

#### Scenario: Add contact succeeds
- **WHEN** user enters a username and taps "Add" in the modal
- **THEN** the system constructs the JID as `username@<xmppDomain>`
- **THEN** the system sends a roster set to the XMPP server
- **THEN** the contact appears in the contacts list
- **THEN** a presence subscription is sent to that JID
- **THEN** the modal closes

#### Scenario: Add contact fails
- **WHEN** the XMPP connection is not available or the roster add fails
- **THEN** the system shows an error message in the modal
- **THEN** the modal remains open

#### Scenario: Empty username validation
- **WHEN** user taps "Add" with an empty username field
- **THEN** the system shows a validation error "Username is required"

### Requirement: Contacts page shows a list of contacts from the XMPP roster
The system SHALL load contacts from the XMPP roster when the contacts page opens and display them in a scrollable list below the "New contact" action.

#### Scenario: Contacts list loads from roster
- **WHEN** the contacts page loads
- **THEN** the system queries the XMPP roster
- **THEN** the user sees the roster contacts in a list below the "New contact" action

#### Scenario: Empty roster
- **WHEN** there are no contacts in the XMPP roster
- **THEN** the list is empty (no special empty state required for initial implementation)
