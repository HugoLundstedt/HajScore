# Firebase-regler (HajScore)

1. Installera [Firebase CLI](https://firebase.google.com/docs/cli) och kör `firebase login`.
2. Koppla projektet: `firebase use <projectId>` (eller init i projektroten).
3. Deploy regler + index + storage:
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes,storage
   ```
   `firebase/firestore.indexes.json` innehåller bl.a. index för **topplista med födelseår** (`born` + `points`). Om Firestore klagar på en annan query (t.ex. prefix-sökning på `name`), följ länken i felmeddelandet i Xcode och lägg till motsvarande index i samma fil, eller skapa i konsolen och exportera.

**Index:** Prefix-sökning på `name` (`>=` och `<`) kan kräva ytterligare index beroende på projekt. Xcode/Firebase loggen visar ofta en länk för att skapa den automatiskt.

**Servervalidering:** Reglerna hindrar inte en bestämd klient från att skriva egna poäng om `update` är tillåtet. För full spärr: Cloud Functions som är enda skrivare till `points`, eller fältmasker / custom claims — se produktdokumentation.
