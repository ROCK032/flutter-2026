# Reading Tracker

**User and purpose**. A student can discover books and track their reading progress on a personal shelf.

**Features and screens**. Catalogue — searchable book list and book details. Shelf — saved books with progress and a shared add/edit form. Account — sign-in, settings/profile and About.

**Data**. Open Library supplies book works with title, author, optional first publication year and a nested edition. A JSON Server mock stores shelf entries with the work ID, copied title and author, pages read, page goal, reading status, an optional start date and notes. The shelf view can show current catalogue details when a work is present in the loaded results.

**Storage and device**. Secure storage saves the demo session token. Shared preferences save theme, query and photo path. A file keeps the last successful catalogue search. The camera optionally takes a profile photo.

**Ownership**. Bassarbek Shynggyskhan owns all features. See TEAM.md.

**Risks**. Catalogue latency is handled with request timeout and cached results. The defence works with deterministic repositories in `USE_FAKES` mode.

**Approval**. Pending instructor confirmation.
