# eschmeyeR 0.0.0.9001

* `search_cas()` and `check_status()` now read the Catalog through the Eschmeyer's Catalog of Fishes (ECoF) Data API of the California Academy of Sciences (<https://collections.calacademy.org/ecof/data/docs>) instead of the page `fishcatget.asp` of the Catalog's website.
* An API key is required. Request one at <https://collections.calacademy.org/ecof/data/> and set it in the environment variable `ECOF_API_KEY`. The environment variable `ECOF_API_URL` changes the address of the API. The section Access of the README gives the limits of each access level and what each function uses.
* `search_cas()` calls `/v1/species?genus=&species=` (`"species"`), `/v1/species?genus=` (`"species_genus"`), `/v1/species?family=` (`"species_family"`) and `/v1/genera?family=` (`"genera_family"`). Lists of more than 500 names are read in several requests.
* The columns are unchanged. Their values come from the fields of the API, not from the text of the page:
  * `record` holds the epithet, what the name was described in, the author and the year; it no longer holds the page number.
  * `scientificNameAuthorship` holds the author of the name only. Text that followed the author on the page ("(ex Reinhardt)", "in Jordan & Hubbs", "(subgenus of Argyrosomus)") is no longer part of it.
  * `scientificName` is filled for every name that has a current name; the page parser left it empty for some entries.
  * Entries the page parser could not read (2 of 111 for *Oncorhynchus* on 2026-12-16) are returned.
* Each request names itself to the server as `eschmeyeR/<version> (ECoF Data API)` (the HTTP user agent).
* A missing key or an error returned by the API (rejected key, limit reached: HTTP 401, 403, 429 and others) stops the function with the message of the API. When the limit of requests per minute is reached, the functions wait for the next minute.
* `rvest` and `glue` are no longer imported; `httr` and `jsonlite` are. `withr` is suggested.
* Tests: offline tests with recorded API responses run without a key; one live test runs when `ECOF_API_KEY` is set.

# eschmeyeR 0.0.0.9000

* Added basic functionality for searching Eschmeyer's Catalog of Fishes
