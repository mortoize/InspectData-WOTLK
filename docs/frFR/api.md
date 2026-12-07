# Ajout de l'API et des callbacks

Les consommateurs utilisent ElvUI[1].InspectData. GetCaracter retourne un instantané partagé et son état.  Utilisez la demande d'une unité adressable, et WatchUnit pour le seul lecteur visible pendant qu'un infobulle en a besoin. Relâchez la montre lorsque cette vue se ferme.  Lisez GetGroup pour la fête ou le raid en cours.

Traiter les instantanés retournés et les tables de groupe en lecture seule. Enregistrez un callback une fois, traitez les notifications UPDATE, ROSTER, PROFESSIONS et PURGED pertinentes, et désabonnement quand terminé.  Après PURGED, déposez les caches d'affichage dérivés sans réécrire immédiatement l'archive effacée.

Un fournisseur métrique utilise Fingerprint et SetMetric, et un fournisseur professionnel utilise SetProfessions avec sa source.  Une écriture métrique pour un instantané remplacé est rejetée. API.txt dans le dossier addon liste les signatures, les durées de vie et les contraintes d'entrée.
