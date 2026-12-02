# Practice 13 notes

## Level 2

If `UsersModel` creates its own repository, I cannot write
`final model = UsersModel(FakeUserRepository(fail: true));`
in the Arrange step because the constructor takes no repository argument.