# B-0258: A server name keeps the delimiter that followed its flag

Domain: data
Kind: defect
Weight: cosmetic
Found: 2026-10-26, the person's answers (q35)
Related: B-0254

## What happens

A name like «🇫🇷 | франция | изенгард1» loses its flag (the country is read from it) but keeps the
delimiter after it: «| франция | изенгард1».

## What should happen

The flag and the delimiter that follows it are both taken off: «франция | изенгард1». The country is
still detected from the flag. K9's location line shows the server's name (the person, 2026-10-26).

## Done

855e085, 575a95d: the flag and the delimiter after it are taken off a server's name; a refresh rewrites a kept subscription row's name and country, so stored names heal; the user's own rows are never touched.
