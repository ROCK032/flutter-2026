# Architecture decisions

All decisions are owned by Bassarbek Shynggyskhan.

| Decision | Reason | Alternative considered |
| --- | --- | --- |
| Use Open Library | Search returns book details and nested editions | Static book catalogue |
| Use a separate shelf endpoint | The shelf can create, update and remove entries | Store the catalogue itself |
| Use repository interfaces | The same screens can use HTTP or a fake | Call HTTP from screens |
| Use work IDs for the join | The same work may have several editions | Join by title |
| Attach the token only to shelf requests | The public catalogue uses its own credentials | Attach it to every request |
| Parse nested editions separately | Validate the fields at the data boundary | Carry untyped maps into screens |
| Cache the last successful query | Show stored results after a network failure | Return unrelated results |
| Persist preferences and photos separately | The preference stores a path to a real file | Store image bytes in preferences |
| Use a single shelf form | Validation applies both when adding and editing | Duplicate the form |
| Switch lists to grids on wide screens | Adapt to landscape and tablet widths | Use a narrow list at every width |
