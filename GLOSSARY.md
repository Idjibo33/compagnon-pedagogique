# Compagnon Pédagogique

Assistant pédagogique hors ligne destiné aux enseignants du primaire (CP au CM2, y compris classes doubles) en zone rurale, pour préparer, structurer, consulter et imprimer des fiches pédagogiques conformes aux programmes scolaires officiels.

## Language

**Compagnon Pédagogique**:
L'application Android autonome qui aide un **Enseignant** à produire des **Fiches pédagogiques** sans connexion internet ni compte.
_Avoid_: Chatbot, LLM, IA générative, appli cloud

**Enseignant**:
L'utilisateur principal de l'application, professeur du primaire (CP au CM2) en milieu rural, souvent interpellé par « Maître / Maîtresse ».
_Avoid_: Utilisateur final, client, élève, parent, admin

**Fiche pédagogique**:
Un document de séance structuré en quatre sections (`Objectifs`, `Déroulement`, `Exercices`, `Corrigé`), appuyé sur les **Programmes officiels** et exportable en PDF prêt à imprimer.
_Avoid_: Prompt, réponse IA, completion, thread, document générique

**Cadrage**:
L'étape de clarification unique (une question maximum) qui précise la classe, la matière ou la durée avant la rédaction de la **Fiche pédagogique**.
_Avoid_: Wizard, formulaire multi-étapes, tunnel de configuration

**Puces Zéro Clavier**:
Les boutons de choix rapide (niveaux `CP`–`CM2`, **Classe double niveau**, matières, durées) permettant à l'**Enseignant** de répondre au **Cadrage** d'un simple tap sans saisir de texte.
_Avoid_: Suggestions IA, tags génériques, autocomplete

**Classe double niveau**:
Une organisation de classe regroupant deux niveaux du primaire dans une même salle (ex. `CE1–CE2`, `CM1–CM2`), traitée comme un choix de premier plan dès le **Cadrage**.
_Avoid_: Multi-tenant, mode avancé, groupe mixte

**Corrigé**:
La section réservée à l'**Enseignant** contenant les réponses aux exercices d'une **Fiche pédagogique**, repliée par défaut et mise en évidence en bandeau inversé en **Mode Plein Soleil**.
_Avoid_: Solutionnaire caché, spoiler, bloc debug

**Programmes officiels**:
Le corpus documentaire scolaire francophone CP–CM2 embarqué hors ligne, dont les extraits sourcés appuient chaque **Fiche pédagogique**.
_Avoid_: Base vectorielle, RAG, index embeddings, vecteurs 384d

**Fichiers d'installation**:
Les ressources locales nécessaires au fonctionnement autonome de l'application, transférables entre collègues via Xender ou carte SD ou téléchargeables en Wi-Fi avec reprise.
_Avoid_: Modèles GGUF, poids quantifiés, assets LLM, blobs

**Mode Plein Soleil**:
Le mode d'affichage global à contraste maximal (WCAG AAA, fond blanc pur, texte noir pur, bordures épaisses noires, bandeau noir inversé pour le **Corrigé**) conçu pour la lecture en extérieur ou en salle très lumineuse sur les trois écrans.
_Avoid_: Mode sombre, dark mode, thème high-contrast local

**Dossier miroir USB**:
Le dossier public accessible sur le téléphone (`Documents/CompagnonPedagogique/`) où chaque PDF exporté est copié pour être récupéré directement sur un ordinateur par câble USB ou partagé via Bluetooth/Xender.
_Avoid_: Bucket, storage externe root, export cloud
