# Manuel d'utilisation — Servicexpress

Servicexpress est une application de gestion pour pressing et blanchisserie au Cameroun. Elle permet de gérer les clients, les commandes, les articles (services), les fournisseurs, les matières premières (détergents, adoucissants, etc.), les dosages et les préparations (traitements du linge). Les montants sont en FCFA et les données restent sur l'appareil.

---

## 1. Rôles et accès

### Caissier (mode par défaut)
- Accès au tableau de bord, aux commandes, aux articles et aux clients
- Consultation uniquement (pas de modification ni de suppression)

### Administrateur
- Accès complet : création, modification, suppression
- Accès aux rapports, fournisseurs, matières premières, dosages, préparations, paramètres
- Activation : appuyer sur les trois points ⋮ → **Admin** → saisir le code PIN (par défaut : `1234`)
- Verrouillage : ⋮ → **Verrouiller**

---

## 2. Navigation

En bas de l'écran, quatre onglets :
- **Accueil** : tableau de bord
- **Commandes** : liste et suivi des commandes
- **Articles** : catalogue des services et leurs prix
- **Clients** : fiche et historique des clients

Sur le tableau de bord, un bouton rapide **Nouvelle commande** permet de créer une commande en un geste.

---

## 3. Tableau de bord

Affiche en un coup d'œil :
- **Chiffre d'affaires aujourd'hui**
- **Valeur du stock** (quantité × prix unitaire de toutes les matières)
- **Dû aux fournisseurs** (total des achats à crédit non réglés)
- Les compteurs de commandes du jour par statut : **En préparation**, **Emballé**, **Prêt pour retrait**, **Livré**
- Une alerte **stock bas** dès qu'une matière première passe sous le seuil défini
- Les **commandes récentes** de la journée
- Accès rapide à **Crédit fournisseurs** (admin)

Tirez vers le bas pour actualiser toutes les données du tableau de bord.

---

## 4. Langue (Français / English)

*Accès : menu ⋮ → Paramètres*

L'application propose deux langues d'affichage : **Français** et **English**.

1. Aller dans **⋮ → Paramètres**
2. Dans la carte du haut, choisir **Langue / Language**
3. Sélectionner **Français** ou **English**
4. L'interface (navigation, commandes, clients, articles, reçu, paramètres) change immédiatement de langue

Le choix est mémorisé et conservé au redémarrage. Les données enregistrées (statuts, modes de tarification) restent stockées en français et sont traduites à l'affichage.

---

## 5. Gestion des articles (services)

*Accès : onglet **Articles**, ou menu ⋮ →*

- **Ajouter** un article : appuyer sur `+` en bas à droite
  - Nom, prix, mode de tarification (**par pièce**, **par kg**, **par set**, **forfait**), catégorie (Lavage, Repassage, Nettoyage à sec, etc.)
- **Modifier** : appuyer sur l'icône crayon
- **Supprimer** : appuyer sur l'icône poubelle
- Les articles de base sont préchargés (lavage chemise, repassage, nettoyage à sec, etc.)
- Le prix s'affiche avec la traduction du mode de tarification (ex. « 2000.00F par pièce » / « per item »)

---

## 6. Gestion des clients

- **Rechercher** un client par nom ou téléphone
- **Ajouter** : `+` en haut à droite (admin) ou depuis le sélecteur de client d'une commande
- **Modifier** : appuyer sur l'icône crayon à côté du client
- **Voir l'historique** des commandes d'un client : appuyer sur la fiche du client
  - Nom, téléphone, total dépensé, nombre de commandes, dernières commandes

---

## 7. Commandes

### Nouvelle commande
1. Appuyer sur **Nouvelle commande** (tableau de bord) ou sur `+`
2. Sélectionner un client dans la liste (ou créer un nouveau client, ou laisser « Client au comptoir »)
3. Définir la **date de livraison** (calendrier, jusqu'à 90 jours)
4. Ajouter les **articles** et les quantités (« Ajouter un produit »)
5. Choisir la **méthode de paiement** :
   - **Espèces** : saisir le **montant reçu**, la **monnaie à rendre** se calcule automatiquement
   - **Mobile Money** : choisir l'opérateur (**MTN MoMo**, **Orange Money** ou **Wave**), saisir le **numéro (+237)** et la **référence de transaction**
6. Appuyer sur **Créer la commande et imprimer le reçu**

Si le montant reçu (espèces) est inférieur au total, la commande est refusée avec un message d'erreur. Pour Mobile Money, un numéro valide (au moins 9 caractères) est exigé. Le reçu affiche la méthode de paiement, l'opérateur, la référence et le numéro.

### Suivi des statuts
Les commandes passent par 4 statuts :
1. **En préparation** — commande en cours de traitement
2. **Emballé** — service effectué et article emballé
3. **Prêt pour retrait** — le client peut venir chercher son linge
4. **Livré** — remis au client

Sur la fiche de commande, le bouton d'action proposé selon le statut :
- **En préparation** → « Marquer Emballé »
- **Emballé** → « Marquer Prêt pour retrait » (une confirmation affiche les articles et consomme automatiquement les matières premières selon les **dosages**)
- **Prêt pour retrait** → « Marquer Livré »

Depuis la liste des commandes, on peut filtrer par statut (Toutes, En préparation, Emballé, Prêt pour retrait, Livré).

> **Important — impact sur le stock :** passer une commande en « Prêt pour retrait » ou « Livré » **déduit** automatiquement les matières premières du stock (selon les dosages). Revenir à un statut antérieur ou supprimer une commande terminée **restitue** le stock. Chaque mouvement est tracé dans l'historique.

### Le reçu
Le reçu affiche : Servicexpress — Pressing & Blanchisserie, le numéro de commande, la date, le client, le détail des articles, le total, le montant reçu, la monnaie rendue, la date de livraison, puis « Merci de votre confiance ». Un bouton **Retour à l'accueil** ramène au tableau de bord.

---

## 8. Fournisseurs

*Accès : menu ⋮ → Fournisseurs (admin seulement)*

Gérez la liste de vos fournisseurs de produits d'entretien :
- **Ajouter** : nom, téléphone, adresse
- **Modifier / Supprimer** : icônes d'action

---

## 9. Matières premières et inventaire

*Accès : menu ⋮ → Matières Premières (admin seulement)*

Gérez votre stock de produits (détergent, adoucissant, détachant, amidon, sacs...). L'écran comporte **trois onglets** :

### Onglet « Stock »
- **Ajouter une matière** (`+`) : nom, unité (L, kg, sac...), fournisseur, seuil d'alerte (réapprovisionnement), seuil critique, stock maximum, numéro de lot, date d'expiration et délai de livraison (jours)
- **Ajouter du stock** : icône chariot → quantité, prix unitaire, fournisseur, référence ; le mouvement est enregistré dans l'historique
- **Ajuster (inventaire physique)** : icône inventaire → saisir la **quantité réellement comptée** ; l'écart est enregistré comme mouvement « ajustement »
- **Modifier / Supprimer** : icônes d'action
- Le stock et le prix moyen sont mis à jour automatiquement
- Chaque matière affiche : stock actuel, valeur du stock, alerte **stock bas / critique / surstock**
- Appuyer sur l'icône **historique** d'une matière affiche tous ses mouvements (entrées, sorties, ajustements, consommation) avec date et notes
- Bouton **Contacter** le fournisseur (téléphone / WhatsApp)

### Onglet « Mouvements »
- Journal complet de tous les mouvements de stock sur une période
- Chaque ligne : matière, quantité (+ entrée / − sortie), type, date, notes
- Trace les achats, les consommations de commandes, les préparations et les ajustements d'inventaire

### Onglet « Réapprovisionner »
- Liste automatique des matières à recommander (stock ≤ seuil, ou sous le stock critique)
- Quantité suggérée calculée pour revenir au niveau souhaité
- Bouton **Ajouter** pour enregistrer rapidement l'achat et remettre le stock à niveau
- Bouton **Contacter le fournisseur** pour passer commande

### Valeur et alertes
- La **valeur du stock** (quantité × prix unitaire) apparaît sur le tableau de bord
- Le tableau de bord signale les matières en **stock bas**
- Les champs lot / expiration permettent de suivre la péremption des produits

---

## 9b. Crédit fournisseurs

*Accès : tableau de bord → **Crédit fournisseurs** (admin seulement)*

Suivez ce que vous devez à vos fournisseurs lorsque vous achetez à crédit.

- Affiche le **total dû** et, pour chaque fournisseur, le montant acheté, le montant déjà payé et le solde restant
- Les achats entièrement réglés (cas des données d'exemple) n'apparaissent pas comme dette
- Bouton **Payer** sur une dette : saisir le montant, choisir **Espèces** ou **Mobile Money** (MTN / Orange), saisir la référence de transaction, puis **Enregistrer**
- Le paiement est déduit du solde dû et un accusé s'affiche

---

## 10. Dosages

*Accès : menu ⋮ → Dosages (admin seulement)*

Les **dosages** définissent la composition de chaque article (quels produits sont utilisés et en quelle quantité **par unité traitée**).

### Exemple
Pour 1 unité de **Lavage + Repassage chemise** :
| Produit d'entretien | Quantité |
|---|---|
| Détergent liquide | 0,050 L |
| Adoucissant | 0,020 L |

### Comment faire
1. Aller dans **⋮ → Dosages**
2. La liste des articles s'affiche avec leur statut (dosage défini ou non)
3. Appuyer sur l'icône crayon d'un article
4. **Ajouter** les produits et leurs quantités
5. Appuyer sur **Enregistrer le dosage**

### Dosages d'exemple
En **⋮ → Paramètres → Données d'exemple**, deux boutons facilitent la mise en route :
- **Charger les dosages d'exemple** : crée automatiquement les matières premières manquantes et remplit les dosages pour tous les articles qui n'en ont pas encore (détergent, adoucissant, amidon, etc.)
- **Supprimer tous les dosages** : vide la liste des dosages par article (action confirmée)

---

## 11. Préparations / Traitements

*Accès : menu ⋮ → Préparations (admin seulement)*

Lancez des traitements de linge et suivez les coûts des produits utilisés.

### Lancer une préparation
1. Appuyer sur `+` en bas à droite
2. Sélectionner l'**article** (seuls les articles avec un dosage défini sont disponibles)
3. Saisir la **quantité** traitée
4. Appuyer sur **Traiter**

### Ce qui se passe automatiquement
- Le système calcule les besoins en produits (dosage × quantité)
- **Déduit** les quantités du stock de matières premières
- Enregistre le **coût total** des produits (prix au moment du traitement)
- La préparation apparaît dans la liste avec le détail des matières consommées

---

## 12. Rapports

*Accès : menu ⋮ → Rapports (admin seulement)*

### Période
Sélectionnez une plage de dates (Du / Au) pour analyser une période spécifique.

### Indicateurs affichés
| Indicateur | Description |
|---|---|
| **Chiffre d'affaires** | Total des ventes sur la période |
| **Coût des préparations** | Coût réel des produits consommés |
| **Marge bénéficiaire** | Chiffre d'affaires − Coût des produits (en FCFA et en %) |
| **Commandes** | Nombre total de commandes |
| **Détail par article** | Répartition du chiffre d'affaires par article |

---

## 13. Paramètres

*Accès : menu ⋮ → Paramètres (admin seulement)*

- **Soutenir l'application** : numéro Orange Money / Mobile Money pour « Achetez-moi un café »
- **Langue / Language** : basculer entre Français et English (voir section 4)
- **Sauvegarde et restauration**
  - **Sauvegarder la base de données** : exporte la base avec horodatage vers un fichier
  - **Restaurer une sauvegarde** : importe un fichier de sauvegarde (remplace toutes les données, confirmation demandée)
- **Données d'exemple**
  - **Charger les dosages d'exemple** (voir section 10)
  - **Supprimer tous les dosages** (confirmation demandée)
- **Sécurité**
  - **Changer le code PIN** : ancien PIN, nouveau PIN, confirmation
  - **Effacer toutes les données** : supprime commandes, clients, articles, dosages, matières premières, fournisseurs et préparations ; les articles de base sont recréés (confirmation demandée)
- **À propos** : version, base de données locale (tout est stocké sur l'appareil)

---

## 14. Connexion entre les modules

```
Fournisseurs ──→ Matières Premières ──→ Dosages ──→ Préparations ──→ Articles ──→ Commandes
     │                  │                                                        │
     │                  └──→ Mouvements de stock (journal) ←──────────────────────┘
     └──→ Crédit fournisseurs (dettes + paiements)
```

### Schéma de fonctionnement
1. **Achetez** des produits d'entretien auprès de **fournisseurs** (stock, avec paiement comptant ou à crédit)
2. Définissez les **dosages** (combien de produit par article)
3. Lancez une **préparation** : les produits sont consommés du stock
4. Les **articles** sont vendus aux clients via les **commandes** (Espèces ou Mobile Money)
5. Passer une commande en « Prêt pour retrait » consomme le stock selon les dosages (tracé dans le journal)
6. Faites un **inventaire physique** régulier pour corriger le stock ; le système suggère les **réapprovisionnements**
7. Réglez vos **dettes** fournisseurs depuis **Crédit fournisseurs**
8. Les **rapports** comparent le chiffre d'affaires au coût des produits consommés

---

## 15. Dépannage

### L'application ne s'ouvre pas
- Vérifier que l'APK correspond à l'architecture de l'appareil (arm64-v8a pour la plupart des appareils récents)

### Le code PIN est perdu
- Contacter le développeur pour réinitialiser

### Stock négatif
- Les préparations et les commandes consomment du stock. Si le stock est insuffisant, l'opération est bloquée avec un message d'erreur. Approvisionnez-vous d'abord via **Ajouter du stock** ou l'onglet **Réapprovisionner**.

### Le stock réel ne correspond pas au stock affiché
- Faites un **inventaire physique** depuis l'onglet **Stock** (icône inventaire) : saisissez la quantité réellement comptée. L'écart est enregistré dans le journal des **Mouvements**.

### Une dette fournisseur semble incorrecte
- Vérifiez les achats et les paiements dans **Crédit fournisseurs**. Le solde = total acheté − total payé. Si un achat a été réglé en espèces, assurez-vous qu'il a été enregistré comme tel (montant payé = total).

### L'interface reste en français après avoir choisi l'anglais
- Vérifier le choix **Langue / Language** dans **⋮ → Paramètres**, puis redémarrer l'application si nécessaire.

### Sauvegarde introuvable
- Les sauvegardes exportées portent le nom `servicexpress_backup_<date>.db`. Gardez-les dans un emplacement connu avant de restaurer.
