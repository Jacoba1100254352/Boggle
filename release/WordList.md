# Letterfen word list

The game ships 78,949 distinct U.S. English spellings from the English Speller Database (SCOWL), dated February 25, 2026. The list is bundled for offline scoring and board review. It includes common two-letter words and words containing “qu”. Entries available only as proper names or acronyms are excluded by retaining lowercase ASCII spellings.

The word list comes from revision `7e99edab8e32f9f9ea2b15f249ca8d4d67237410` of [SCOWL](https://github.com/en-wl/wordlist/tree/7e99edab8e32f9f9ea2b15f249ca8d4d67237410), tag `rel-2026.02.25`. From a checkout of that revision, run the commands below, then copy the resulting dictionary and SCOWL’s full Copyright file into the app resources as `dictionary.txt` and `WordListLicense.txt`.

```sh
python3 combine.py create-db scowl.db
python3 scowl --db scowl.db word-list 60 A 1 --regions=US --wo-poses=abbr --wo-pos-categories=nonword,special,wordpart --deaccent > words.txt
LC_ALL=C grep -Ex '[a-z]{2,}' words.txt | LC_ALL=C sort -u > dictionary.txt
```

The LF-terminated UTF-8 dictionary has SHA-256 `6395148e18358eaef42fd7fd0d4b36ca15259e702eca0cbcc20526398d023f05`. The complete upstream notices accompany the dictionary in the app, in Game Setup under Word list credits, and in the [distribution license](../Boggle/WordListLicense.txt).

> Copyright 2000-2026 by Kevin Atkinson
>
> Permission to use, copy, modify, distribute, and sell any part of SCOWLv2, or
> word lists created from it, is hereby granted without fee, provided that the
> above copyright notice appears in all copies and that both the above
> copyright notice and this notice appear in supporting documentation.  Kevin
> Atkinson makes no representations about the suitability of this database for
> any purpose.  It is provided "as is" without express or implied warranty.
