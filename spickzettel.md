Mit Text auf der Kommandozeile arbeiten
=====================================

Die Kommandozeile (auch bekannt als Command Line Interface, CLI, oder einfach "Terminal") ist eine reine Text-Schnittstelle zum Ausführen von Befehlen auf einem Computer. Wenn du schon mal einen Hackerfilm aus den 1980ern gesehen hast, wie *WarGames*, in dem jemand vor einem schwarzen Bildschirm sitzt und Befehl für Befehl eintippt, dann ist genau das gemeint.

Du hast einen Prompt, in den du einen Befehl eintippen und mit 'Enter' ausführen kannst. Ein Beispielbefehl wäre:

	touch neuedatei.txt

Dieser Befehl erstellt eine Datei namens `neuedatei.txt`.

Wie man die Kommandozeile öffnet
------------------------------

**Mac OS X:** Gehe zu /Programme/Dienstprogramme und klicke auf "Terminal", oder suche über Spotlight nach "Terminal".

**Linux (Desktop):** Du kannst die Anwendung "Terminal" über das Dash suchen. Aber seien wir ehrlich: Wenn du Linux benutzt, brauchst du dieses Tutorial wahrscheinlich nicht.

**Windows:** Windows ist ein Sonderfall. Wenn du im Startmenü "Ausführen" anklickst, "cmd" eintippst und Enter drückst, öffnet sich die Windows-Version der Kommandozeile. Leider funktioniert die Windows-Kommandozeile etwas anders, daher solltest du für diese Beispiele Cygwin installieren, das eine Linux-artige Kommandozeile nachbildet:

http://www.cygwin.com/

Ein paar Details mehr
--------------------

Befehle haben meist folgendes Format:

	[Name des Befehls] [Option] [Option] [Option] ...

Der Prompt zeigt dir außerdem, in welchem Verzeichnis du dich gerade befindest. Das ist wichtig, denn wenn du einen Befehl ausführst, der einen Datei- oder Verzeichnisnamen enthält, kannst du diesen auf zwei Arten angeben:

#### Relative Pfade

Ein relativer Pfad gibt an, wo sich eine Datei oder ein Verzeichnis *relativ* zu deinem aktuellen Verzeichnis befindet. Nehmen wir an, du befindest dich im Unterverzeichnis `videos` des Verzeichnisses `files`. Du siehst diesen Prompt:

	/files/videos$

Führst du einen Befehl wie `touch neuedatei.txt` aus, wird `neuedatei.txt` im aktuellen Verzeichnis erstellt. Relative Pfade beginnen nicht mit einem Schrägstrich.

#### Absolute Pfade

Ein absoluter Pfad gibt an, wo sich eine Datei oder ein Verzeichnis auf dem Computer befindet, ausgehend von der obersten Ebene. Nehmen wir wieder an, du befindest dich im Unterverzeichnis `videos` des Verzeichnisses `files`.

	/files/videos$

Führst du einen Befehl wie `touch /files/music/newfile.txt` aus, wird `newfile.txt` in einem anderen Ordner erstellt, nämlich im Unterordner `music` des Ordners `files`. *Absolute Pfade beginnen mit einem Schrägstrich.*

Verwendest du einen absoluten Pfad, macht der Befehl immer dasselbe, egal aus welchem Verzeichnis heraus du ihn ausführst.

Diese beiden Befehle haben also das gleiche Ergebnis, wenn du dich im Verzeichnis `/files/videos` befindest:

	/files/videos$ rm video.mp4
	(Löscht die Datei `video.mp4` im aktuellen Verzeichnis)

	/files/videos$ rm /files/videos/video.mp4
	(Löscht `video.mp4` im Verzeichnis /files/videos/, welches zufällig das aktuelle Verzeichnis ist)

Die gleichen beiden Befehle haben NICHT das gleiche Ergebnis, wenn du dich in einem anderen Verzeichnis befindest:

	/files/text$ rm video.mp4
	(Versucht stattdessen, die Datei video.mp4 im Unterverzeichnis 'text' zu löschen,
	weil das das aktuelle Verzeichnis ist)

	/files/text$ rm /files/videos/video.mp4
	(Löscht die Datei im Verzeichnis /files/videos/, obwohl das nicht das aktuelle Verzeichnis ist)

Merke:

**Ein Pfad, der mit einem Schrägstrich beginnt**, bedeutet, dass du den kompletten Pfad angibst und dein aktuelles Verzeichnis dabei egal ist.
**Ein Pfad ohne führenden Schrägstrich** bedeutet, dass der Pfad ausgehend von deinem aktuellen Verzeichnis gilt.

Wenn du dir nicht sicher bist, in welchem Verzeichnis du dich befindest, kannst du den Befehl `pwd` (Print Working Directory) benutzen, um den absoluten Pfad des aktuellen Verzeichnisses zu erhalten.

	~$ pwd
	/Users/Noah

Dateimuster
-------------

In den meisten Fällen, in denen du einen Datei- oder Verzeichnisnamen angeben musst, kannst du auch ein allgemeines **Muster** angeben, auf das mehrere Dateien zutreffen können. Es gibt dabei viele Feinheiten, aber die grundlegendste Variante ist der Stern (*), der für "alles" steht. Er wird auch als Wildcard bezeichnet.

	Löscht jede Datei im aktuellen Verzeichnis
	/files$ rm *

	Löscht jede Datei, die auf '.txt' endet
	/files$ rm *.txt

	Löscht jede Datei, die mit 'data' beginnt
	/files$ rm data*

Navigieren
----------

Die zwei wichtigsten Befehle, um zu sehen bzw. zu ändern, in welchem Verzeichnis sich der Prompt befindet, sind `cd` und `ls`.

`cd` ist ein Befehl, um das aktuelle Verzeichnis zu wechseln, und muss von einem Verzeichnis gefolgt werden, zu dem du wechseln möchtest. Du kannst einen absoluten oder relativen Pfad angeben.

	Das bringt dich nach /files/videos
	/files$ cd videos	
	/files/videos$

	Das bringt dich nach /videos, und dann in das Unterverzeichnis vines
	/files$ cd /videos
	/videos$ cd vines
	/videos/vines$

Du kannst auch mehrere Ebenen auf einmal überspringen, wenn du willst.

	Das bringt dich nach /files/videos/short
	/files$ cd videos/short

Mit `cd ..` kannst du eine Ebene nach oben gehen, ins übergeordnete Verzeichnis.

	Das bringt dich nach /files
	/files/videos$ cd ..

`ls` listet die Dateien im aktuellen Verzeichnis auf. Das ist praktisch, um herauszufinden, wo du bist, welche Dateien existieren und welche Unterordner es gibt.

	/photos$ ls	
	thumbnails  photo1.jpg  photo2.jpg

Mit `ls -l` wird die Liste untereinander ausgegeben, mit vielen zusätzlichen Informationen zu Dateigröße, Berechtigungen und letztem Änderungsdatum:

	/photos$ ls -l
	-rw-rw-r-- 1 noah noah 58133 Oct 22 17:13 photo1.jpg
	-rw-rw-r-- 1 noah noah 75640 Oct 22 17:13 photo2.jpg
	drwxrwxr-x 2 noah noah 4096  Oct 22 17:13 thumbnails

Wenn du einen Verzeichnis- oder Dateinamen eintippst, kannst du die 'Tab'-Taste drücken, um ihn automatisch zu vervollständigen, falls das eindeutig möglich ist. Zum Beispiel, im Ordner /photos, wenn du eintippst:

	/photos$ cd thu

und 'Tab' drückst, wird der Rest ergänzt und du siehst:

	/photos$ cd thumbnails

Gibt es allerdings mehr als eine mögliche Datei bzw. ein Verzeichnis, die zu dem passen, was du bisher eingetippt hast, funktioniert das nicht. Tippst du:

	/photos$ rm pho

und drückst 'Tab', passiert nichts, weil du sowohl `photo1.jpg` als auch `photo2.jpg` meinen könntest.

Befehlsausgabe
--------------

Alle Befehle, um die es hier geht, geben ihr Ergebnis als Text aus. Wenn du den Befehl mit 'Enter' ausführst, wird eine Reihe von Ausgabezeilen unterhalb des Prompts ausgedruckt. Zum Beispiel gibt `head [datei]` die ersten 10 Zeilen einer Datei aus.
	
	/files$ head names.txt
	Dan Sinker
	Erika Owens
	Noah Veltman
	Annabel Church
	Friedrich Lindenberg
	Sonya Song
	Mike Tigas
	Brian Abelson
	Manuel Aristaran
	Stijn Debrouwere
	/files$

Nachdem die Ausgabe ausgedruckt wurde, bekommst du wieder einen frischen Prompt. Das ist praktisch, wenn du einfach nur etwas ansehen willst, aber oft möchtest du eines von zwei Dingen tun: **die Ausgabe in eine Datei schreiben**, oder **die Ausgabe als Eingabe an einen anderen Befehl weiterreichen**.

### Die Ausgabe in eine Datei schreiben

So kannst du die Ausgabe in eine neue Datei schreiben:

	/files$ head names.txt > erste10namen.txt

Falls erste10namen.txt noch nicht existiert, wird sie erstellt. Existiert sie bereits, wird sie überschrieben.

So kannst du die Ausgabe an das Ende einer bestehenden Datei anhängen:

	/files$ head names.txt >> allenamen.txt

Das fügt die Ausgabe als 10 neue Zeilen am Ende von allenamen.txt hinzu.

### Die Ausgabe als Eingabe an einen anderen Befehl weiterreichen

Du kannst die Ausgabe mit dem Pipe-Symbol (|) an einen anderen Befehl weiterreichen. Der Befehl `grep` durchsucht Text nach Treffern (dazu später mehr), also könntest du damit die ersten 10 Zeilen einer Datei ausgeben und darin nach "Steve" suchen:

	/files$ head names.txt | grep "Steve"

Das ist im Grunde dasselbe wie:

	/files$ head names.txt > temporaeredatei.txt
	/files$ grep "Steve" temporaeredatei.txt

Aber anstatt die Ausgabe erst in eine Datei zu schreiben und dann den zweiten Befehl auf diese Datei anzuwenden, leitest du die Ausgabe direkt vom ersten in den zweiten Befehl weiter. Du kannst beliebig viele davon aneinanderhängen:

	/files$ grep "United States" addresses.csv | grep "California" | head

Das durchsucht die Datei addresses.csv nach Zeilen, die den Ausdruck "United States" enthalten, durchsucht dann die Ergebnisse nach Zeilen, die das Wort "California" enthalten, und gibt dann die ersten 10 dieser Treffer aus.

Grep
----

Der Befehl `grep` lässt dich eine Datei (oder mehrere Dateien) nach einer Zeichenfolge durchsuchen. Standardmäßig gibt er jede Zeile aus, die zu deiner Suche passt.

Gib alle Zeilen aus, die das Wort "darkwing" enthalten:

	/files$ grep "darkwing" famousducks.txt

Dasselbe wie oben, aber die Suche ignoriert Groß-/Kleinschreibung:

	/files$ grep -i "darkwing" famousducks.txt

Finde Treffer für genau das *Wort* "Donald" in einer Datei - Wörter, die "Donald" nur enthalten, wie "McDonald", zählen nicht:

	grep -w "Donald" famousducks.txt

Finde Treffer für "McDuck" in jeder Datei im aktuellen Verzeichnis:

	grep "McDuck" *

Finde Treffer für "McDuck" in jeder Datei im aktuellen Verzeichnis UND in allen Unterverzeichnissen, bis ganz nach unten:

	grep -r "McDuck" *

Gib für jeden Treffer von "Howard" diese Zeile UND die 4 Zeilen danach aus (5 Zeilen insgesamt):

	grep -A 4 "Howard" famousducks.txt

Gib für jeden Treffer von "Howard" diese Zeile UND die 4 Zeilen davor aus (5 Zeilen insgesamt):

	grep -B 4 "Howard" famousducks.txt

Gib für jeden Treffer von "Howard" diese Zeile UND die 4 Zeilen davor UND die 4 Zeilen danach aus (9 Zeilen insgesamt):

	grep -C 4 "Howard" famousducks.txt

Statt der Treffer-Zeilen selbst, gib die Dateinamen aus, in denen deine Suche Treffer hatte:

	grep -l "Daffy" *

Gib nur die Anzahl der Treffer aus:

	grep -c "Daffy" *

Zeige die Zeilennummern zusammen mit den Treffer-Zeilen:

	grep -n "Daffy" famousducks.txt

Cat
---

Der Befehl `cat` fügt mehrere Dateien zusammen. Das hier gibt drei Dateien hintereinander aus, als wären sie eine einzige Datei:

	cat turkey.txt duck.txt chicken.txt

Denk daran, dass dies die Ausgabe nur in dein Terminal ausdruckt. Wahrscheinlicher willst du eine neue Datei erstellen, die alle drei zusammenfasst:

	cat turkey.txt duck.txt chicken.txt > turducken.txt

turducken.txt enthält dann alle Zeilen aus turkey.txt, gefolgt von allen Zeilen aus duck.txt, gefolgt von allen Zeilen aus chicken.txt.

Willst du ALLE Dateien in einem Verzeichnis zusammenfassen, kannst du eine Wildcard benutzen:

	cat * > allefilenzusammen.txt

Head
----

Der Befehl `head` gibt die ersten 10 Zeilen einer Datei aus:

	/files$ head names.txt

Du kannst auch eine andere Anzahl an Zeilen angeben. Das hier gibt die ersten 15 Zeilen einer Datei aus:

	/files$ head -n 15 names.txt

Oder, wenn du die ganze Datei ausgeben willst, aber die LETZTEN 15 Zeilen weglassen möchtest, kannst du eine negative Zahl angeben:

	/files$ head -n -15 names.txt

Ein nützlicher Einsatzzweck von head ist, schnell in eine große Textdatei hineinzuschauen, ohne warten zu müssen, bis ein Texteditor sie lädt. Das wird richtig wichtig, wenn es sich um eine 1-GB-Datei handelt!

Tail
----

Der Befehl `tail` ist das Gegenteil von head. Er gibt die letzten 10 Zeilen einer Datei aus:

	/files$ tail names.txt

Das hier gibt die letzten 15 Zeilen einer Datei aus:

	/files$ tail -n 15 names.txt

Oder, wenn du die ganze Datei ausgeben willst, aber die ERSTEN 15 Zeilen weglassen möchtest, kannst du ein Pluszeichen voranstellen:

	/files$ tail -n +16 names.txt

Das ist hilfreich, wenn du zum Beispiel die Kopfzeile aus einer CSV-Datei entfernen willst:

	/files$ tail -n +2 names.txt > names-ohne-kopfzeile.txt

Verschiedenes
-------------

Wenn du einfach nur den gesamten Inhalt einer Datei in dein Terminal ausdrucken willst, kannst du `cat` benutzen, ohne es mit irgendetwas zu kombinieren. Das widerspricht zwar eigentlich dem Sinn von `cat`, ist aber ein praktischer Trick.

	/files$ cat address.txt
	1600 Pennsylvania Avenue
	Washington, DC 20500

Willst du es genauer wissen und eine Datei in einem Texteditor öffnen, der direkt in deinem Terminal eingebaut ist, kannst du `nano` ausprobieren:

	/files$ nano address.txt

Wie viele Zeilen hat names.txt?

	/files$ wc -l names.txt
	18

Reguläre Ausdrücke
-------------------

Wenn du mit `grep` suchst, kannst du nach einem einfachen Ausdruck aus Buchstaben, Zahlen und Leerzeichen suchen. Willst du aber nach einem Muster suchen, kannst du einen sogenannten **regulären Ausdruck** benutzen. Reguläre Ausdrücke verwenden Sonderzeichen, um Muster darzustellen, wie "eine beliebige Zahl", "ein beliebiger Buchstabe", "X oder Y", "mindestens drei Kleinbuchstaben" und so weiter.

Wir kümmern uns hier nicht um alle Feinheiten, aber ein nützlicher Operator ist der Punkt (.). In der Sprache der regulären Ausdrücke bedeutet das "ein beliebiges Zeichen". Du kannst also nach so etwas suchen:

	/files$ grep -i "car.s" dictionary.txt

Das würde Wörter wie `cards`, `carts`, `cares` und so weiter finden. Es würde auch mitten in der Phrase "scar story" treffen (SCAR S...), weil "ein beliebiges Zeichen" wirklich JEDES Zeichen bedeutet, einschließlich Leerzeichen oder Satzzeichen.

Noch ein Beispiel:

	/files$ grep -i ".e.st" dictionary.txt

Das würde Dinge wie `least`, `beast` und `heist` finden.

Es gibt viele Wege zum Ziel
------------------------------

Es gibt oft mehrere, gleichermaßen sinnvolle Befehle oder Befehlskombinationen, um dasselbe Ergebnis zu erreichen.

Beispiel:

	/files$ head -n 12 names.txt | tail -n 5
	(Gib die ersten 12 Zeilen aus, und davon dann die letzten 5 Zeilen)

	ist dasselbe wie

	/files$ tail -n +8 names.txt | head -n 5
	(Gib alles ab Zeile 8 aus, davon dann die ersten 5 Zeilen)

	ist im Grunde auch dasselbe wie:

	/files$ tail -n +8 names.txt > temporaeredatei.txt
	/files$ head -n 5 temporaeredatei.txt
	/files$ rm temporaeredatei.txt
	(Speichere alles ab Zeile 8 in eine temporäre Datei, gib die ersten 5 Zeilen
	davon aus, und lösche die temporäre Datei wieder)

---

## Fragen/Kommentare/Vorschläge

Deutsche Übersetzung von [Nicola Spieser](https://github.com/redbasecap), auf Basis des Originals von:

Noah Veltman  
Web: http://noahveltman.com  
Twitter: [@veltman](http://twitter.com/veltman)  
Email: [noah@noahveltman.com](mailto:noah@noahveltman.com)  

Original-Repository: [github.com/veltman/clmystery](https://github.com/veltman/clmystery)
