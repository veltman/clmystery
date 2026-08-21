#!/usr/bin/env bash
# Test harness for the German clmystery rewrite.
# Verifies the solution chain still works and structural invariants hold.
# Usage: ./test_harness.sh [clue-marker] [solution-name]
#   clue-marker:    the word used in fall/tatort/hinweis2/anleitung (default: TATSPUR)
#   solution-name:  the name to feed the solution checker (default: "Jeremy Bowers")

set -u
cd "$(dirname "$0")"

MARKER="${1:-TATSPUR}"
SUSPECT="${2:-Jeremy Bowers}"
FAIL=0
PASS=0

ok()   { PASS=$((PASS+1)); echo "  OK   $1"; }
bad()  { FAIL=$((FAIL+1)); echo "  FAIL $1"; }

echo "=== 1. Solution checker ==="
HASHER="$(command -v md5 || command -v md5sum)"
RESULT=$(echo "$SUSPECT" | "$HASHER" | grep -qif /dev/stdin kodiert && echo CORRECT || echo WRONG)
[ "$RESULT" = "CORRECT" ] && ok "md5 check accepts '$SUSPECT'" || bad "md5 check rejects '$SUSPECT'"

REVEAL_RAW=$(sed -n '/Z/p' kodiert | tail -n 6 | cut -c 8,22,23,41)
REVEAL_FIRST=$(echo "$REVEAL_RAW" | cut -c1 | tr -d '\n')
REVEAL_LAST=$(echo "$REVEAL_RAW" | rev | cut -c1 | rev | tr -d '\n')
if [ "$REVEAL_FIRST" = "JEREMY" ] && [ "$REVEAL_LAST" = "BOWERS" ]; then
  ok "reveal cipher still spells JEREMY / BOWERS"
else
  bad "reveal cipher broken: got '$REVEAL_FIRST' / '$REVEAL_LAST'"
fi

echo "=== 2. Golden path ==="
MARKER_COUNT=$(grep -c "$MARKER" fall/tatort 2>/dev/null)
[ "$MARKER_COUNT" = "3" ] && ok "marker '$MARKER' appears exactly 3x in fall/tatort" || bad "marker '$MARKER' count = $MARKER_COUNT (expected 3)"

ANNABEL_COUNT=$(grep -c "Annabel" fall/personen)
[ "$ANNABEL_COUNT" = "4" ] && ok "'Annabel' appears 4x in fall/personen" || bad "'Annabel' count = $ANNABEL_COUNT (expected 4)"

SUN_LINE=$(sed -n '40p' fall/strassen/Hart_Place)
echo "$SUN_LINE" | grep -q "47246024" && ok "Hart Place line 40 -> befragung-47246024" || bad "Hart Place line 40 = '$SUN_LINE'"

CHURCH_LINE=$(sed -n '179p' fall/strassen/Buckingham_Place)
echo "$CHURCH_LINE" | grep -q "699607" && ok "Buckingham Place line 179 -> befragung-699607" || bad "Buckingham Place line 179 = '$CHURCH_LINE'"

BOWERS_LINE=$(sed -n '284p' fall/strassen/Dunstable_Road)
echo "$BOWERS_LINE" | grep -q "9620713" && ok "Dunstable Road line 284 -> befragung-9620713" || bad "Dunstable Road line 284 = '$BOWERS_LINE'"

# The witness interview must still contain the vehicle description tokens
WITNESS=$(cat fall/befragungen/befragung-699607)
echo "$WITNESS" | grep -qi "Honda" && ok "befragung-699607 mentions Honda" || bad "befragung-699607 missing Honda"
echo "$WITNESS" | grep -q "L337" && ok "befragung-699607 mentions plate L337" || bad "befragung-699607 missing L337"
echo "$WITNESS" | grep -q '"9"' && ok "befragung-699607 mentions plate ends in 9" || bad "befragung-699607 missing ends-in-9"

VEHICLE_MATCH_COUNT=$(grep -A5 "L337" fall/fahrzeuge | grep -c "Jeremy Bowers")
[ "$VEHICLE_MATCH_COUNT" = "1" ] && ok "fahrzeuge: L337 block still contains Jeremy Bowers" || bad "fahrzeuge L337/Jeremy Bowers match = $VEHICLE_MATCH_COUNT"

BOWERS_BLOCK=$(grep -A5 "^Kennzeichen L3375A9$" fall/fahrzeuge)
echo "$BOWERS_BLOCK" | grep -q "^Marke: Honda$" && ok "Bowers' vehicle record: Marke: Honda intact" || bad "Bowers' vehicle record missing Marke: Honda -- got: $BOWERS_BLOCK"
echo "$BOWERS_BLOCK" | grep -q "^Farbe: Blau$" && ok "Bowers' vehicle record: Farbe: Blau intact" || bad "Bowers' vehicle record missing Farbe: Blau -- got: $BOWERS_BLOCK"

BLUE_L337_COUNT=$(grep -A5 "L337" fall/fahrzeuge | grep -c "^Farbe: Blau$")
[ "$BLUE_L337_COUNT" = "10" ] && ok "L337 blue-Honda-candidate block still has 10 blue entries" || bad "L337 blue entries = $BLUE_L337_COUNT (expected 10)"

TOTAL_BLUE_COUNT=$(grep -c "^Farbe: Blau$" fall/fahrzeuge)
[ "$TOTAL_BLUE_COUNT" = "445" ] && ok "total 'Farbe: Blau' count matches baseline 'Color: Blue' count (445)" || bad "total Farbe: Blau count = $TOTAL_BLUE_COUNT (expected 445)"

BOWERS_MEMBERSHIPS=$(cat fall/mitgliedschaften/AAA fall/mitgliedschaften/Delta_SkyMiles fall/mitgliedschaften/Terminal_City_Library fall/mitgliedschaften/Museum_of_Bash_History 2>/dev/null | grep -c "Jeremy Bowers")
[ "$BOWERS_MEMBERSHIPS" = "4" ] && ok "Jeremy Bowers is member of all 4 key clubs" || bad "Jeremy Bowers membership count = $BOWERS_MEMBERSHIPS (expected 4)"

GERMUSKA_MEMBERSHIPS=$(cat fall/mitgliedschaften/AAA fall/mitgliedschaften/Delta_SkyMiles fall/mitgliedschaften/Terminal_City_Library fall/mitgliedschaften/Museum_of_Bash_History 2>/dev/null | grep -c "Joe Germuska")
[ "$GERMUSKA_MEMBERSHIPS" = "2" ] && ok "Joe Germuska (decoy) is member of only 2 clubs" || bad "Joe Germuska membership count = $GERMUSKA_MEMBERSHIPS (expected 2)"

echo "=== 3. Structural invariants (git HEAD baseline, English paths) ==="
BASE_REF="${BASE_REF:-master}"
STREET_MISMATCH=0
if git rev-parse --verify "$BASE_REF" >/dev/null 2>&1; then
  while IFS= read -r f; do
    base_lc=$(git show "$BASE_REF:$f" 2>/dev/null | wc -l | tr -d ' ')
    fname="$(basename "$f")"
    cur_lc=$(wc -l < "fall/strassen/$fname" 2>/dev/null | tr -d ' ')
    if [ "$base_lc" != "$cur_lc" ]; then
      STREET_MISMATCH=$((STREET_MISMATCH+1))
      echo "    line count changed: $fname ($base_lc -> $cur_lc)"
    fi
  done < <(git ls-tree -r --name-only "$BASE_REF" -- mystery/streets)
  [ "$STREET_MISMATCH" = "0" ] && ok "all street files have identical line counts vs $BASE_REF" || bad "$STREET_MISMATCH street file(s) changed line count"

  INTERVIEW_MARKER_MISMATCH=0
  while IFS= read -r f; do
    fname="$(basename "$f")"
    base_ids=$(git show "$BASE_REF:$f" 2>/dev/null | grep -o "SEE INTERVIEW #[0-9]*" | sed -E 's/^SEE INTERVIEW/X/' | sort)
    cur_ids=$(grep -oE "SIEHE BEFRAGUNG #[0-9]*" "fall/strassen/$fname" 2>/dev/null | sed -E 's/^SIEHE BEFRAGUNG/X/' | sort)
    if [ -n "$base_ids" ] && [ "$base_ids" != "$cur_ids" ]; then
      INTERVIEW_MARKER_MISMATCH=$((INTERVIEW_MARKER_MISMATCH+1))
      echo "    interview refs changed: $fname"
    fi
  done < <(git ls-tree -r --name-only "$BASE_REF" -- mystery/streets)
  [ "$INTERVIEW_MARKER_MISMATCH" = "0" ] && ok "all (file,line,interview-id) triples preserved vs $BASE_REF" || bad "$INTERVIEW_MARKER_MISMATCH street file(s) with changed interview refs"
else
  echo "  SKIP (no $BASE_REF ref to diff against)"
fi

# Out-of-range addresses are intentional red herrings in the original game
# (most 'people' entries point past the end of a 300-line street file).
# We only assert this count is UNCHANGED vs baseline, not that it's zero.
PEOPLE_RANGE_FAIL=0
while IFS=$'\t' read -r name gender age address; do
  street=$(echo "$address" | sed -E 's/, Zeile [0-9]+$//')
  line=$(echo "$address" | grep -oE '[0-9]+$')
  fname="fall/strassen/${street// /_}"
  if [ -f "$fname" ]; then
    lc=$(wc -l < "$fname" | tr -d ' ')
    if [ "$line" -gt "$lc" ]; then
      PEOPLE_RANGE_FAIL=$((PEOPLE_RANGE_FAIL+1))
    fi
  fi
done < <(tail -n +9 fall/personen)
if git rev-parse --verify "$BASE_REF" >/dev/null 2>&1; then
  BASE_PEOPLE_RANGE_FAIL=0
  while IFS=$'\t' read -r name gender age address; do
    street=$(echo "$address" | sed -E 's/, line [0-9]+$//')
    line=$(echo "$address" | grep -oE '[0-9]+$')
    fname="fall/strassen/${street// /_}"
    if [ -f "$fname" ]; then
      lc=$(wc -l < "$fname" | tr -d ' ')
      if [ "$line" -gt "$lc" ]; then
        BASE_PEOPLE_RANGE_FAIL=$((BASE_PEOPLE_RANGE_FAIL+1))
      fi
    fi
  done < <(git show "$BASE_REF:mystery/people" 2>/dev/null | tail -n +9)
  [ "$PEOPLE_RANGE_FAIL" = "$BASE_PEOPLE_RANGE_FAIL" ] && ok "out-of-range people-address count unchanged vs $BASE_REF ($PEOPLE_RANGE_FAIL)" || bad "out-of-range people-address count = $PEOPLE_RANGE_FAIL (baseline: $BASE_PEOPLE_RANGE_FAIL)"
else
  echo "  SKIP (no $BASE_REF ref to diff against)"
fi

for m in Fitness_Galaxy AAA United_MileagePlus Delta_SkyMiles Terminal_City_Library Museum_of_Bash_History; do
  [ -f "fall/mitgliedschaften/$m" ] && ok "membership file fall/mitgliedschaften/$m exists (referenced in hints/clues)" || bad "membership file fall/mitgliedschaften/$m MISSING"
done

INTERVIEW_COUNT=$(ls fall/befragungen | wc -l | tr -d ' ')
[ "$INTERVIEW_COUNT" = "425" ] && ok "425 befragung-* files present" || bad "befragung-* file count = $INTERVIEW_COUNT (expected 425)"
LEFTOVER=$(ls fall/befragungen | grep -c "^interview-" || true)
[ "$LEFTOVER" = "0" ] && ok "no leftover interview-* filenames" || bad "$LEFTOVER leftover interview-* filenames"

echo "=== 4. No-English sweep ==="
ENGLISH_HITS=$(grep -rlEi '\b(the|and|said|with|from|this|that|have|were|line)\b' \
  --include='*' . \
  --exclude-dir='.git' \
  --exclude='LICENSE.md' \
  --exclude='test_harness.sh' \
  --exclude='spickzettel.pdf' \
  --exclude='kodiert' \
  2>/dev/null | grep -v '^\./README.md$' | wc -l | tr -d ' ')
echo "  files with likely-English words (excluding LICENSE.md, README.md link section): $ENGLISH_HITS"
if [ "$ENGLISH_HITS" -gt 0 ]; then
  echo "  files:"
  grep -rlEi '\b(the|and|said|with|from|this|that|have|were|line)\b' \
    --include='*' . \
    --exclude-dir='.git' \
    --exclude='LICENSE.md' \
    --exclude='test_harness.sh' \
    --exclude='spickzettel.pdf' \
    --exclude='kodiert' \
    2>/dev/null | grep -v '^\./README.md$' | sed 's/^/    /'
fi

echo ""
echo "=== SUMMARY: $PASS passed, $FAIL failed ==="
[ "$FAIL" = "0" ]
