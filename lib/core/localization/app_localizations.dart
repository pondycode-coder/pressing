import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../database/database_service.dart';

/// Langue de l'application, persistée dans la table settings (clé: language).
final localeProvider =
    StateNotifierProvider<LocaleNotifier, Locale>((ref) => LocaleNotifier());

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('fr')) {
    _init();
  }

  Future<void> _init() async {
    try {
      final lang = await DatabaseService.getSetting('language');
      state = _normalize(lang ?? 'fr');
    } catch (_) {
      // garder le français par défaut
    }
  }

  Future<void> setLanguage(String code) async {
    state = _normalize(code);
    await DatabaseService.setSetting('language', code);
  }

  static Locale _normalize(String code) =>
      code == 'en' ? const Locale('en') : const Locale('fr');
}

/// Localisation FR/EN. La clé est le texte français (source) ; le texte
/// anglais est fourni par [_en]. Si la traduction manque, le français est
/// retourné — l'application reste jamais avec une clé brute affichée.
class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  static const supportedLocales = [Locale('fr'), Locale('en')];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static AppLocalizations? maybeOf(BuildContext context) =>
      Localizations.of<AppLocalizations>(context, AppLocalizations);

  /// Traduit [fr] en anglais si la langue active est l'anglais.
  /// [enOverride] permet de désambiguïser les homonymes (ex: "Reçu").
  String tr(String fr, [String? enOverride]) {
    if (locale.languageCode != 'en') return fr;
    return enOverride ?? _en[fr] ?? fr;
  }

  static const Map<String, String> _en = {
    // --- Navigation / shell ---
    'Accueil': 'Home',
    'Commandes': 'Orders',
    'Articles': 'Articles',
    'Clients': 'Customers',
    'Nouvelle commande': 'New order',
    'Fonctionnalités': 'Features',

    // --- Communs ---
    'Annuler': 'Cancel',
    'Supprimer': 'Delete',
    'Enregistrer': 'Save',
    'Erreur': 'Error',
    'Nom': 'Name',
    'Téléphone': 'Phone',
    'Total': 'Total',
    'Reçu': 'Received',
    'Rendu': 'Change',
    'Oui': 'Yes',
    'Non': 'No',

    // --- Statuts de commande ---
    'Toutes': 'All',
    'En préparation': 'In preparation',
    'Préparation': 'Preparation',
    'Emballé': 'Packed',
    'Prêt pour retrait': 'Ready for pickup',
    'Retrait': 'Pickup',
    'Livré': 'Delivered',

    // --- Tableau de bord ---
    "Chiffre d'affaires aujourd'hui": "Today's revenue",
    'stock bas': 'low stock',
    'matières premières en stock bas': 'raw materials low in stock',
    'Commandes récentes': 'Recent orders',
    "Aucune commande aujourd'hui": 'No orders today',
    'Aucune commande': 'No orders',

    // --- Commande (détail) ---
    'Commande #': 'Order #',
    'Commande introuvable': 'Order not found',
    'Client': 'Customer',
    'Créée le': 'Created',
    'Livraison prévue': 'Expected delivery',
    'Marquer Emballé': 'Mark as Packed',
    'Marquer Prêt pour retrait': 'Mark as Ready for pickup',
    'Marquer Livré': 'Mark as Delivered',
    'Voir le reçu': 'View receipt',
    'Supprimer la commande': 'Delete order',
    'Cette action est irréversible. Les revenus du jour seront mis à jour.':
        'This action cannot be undone. Today\'s revenue will be updated.',

    // --- Nouvelle commande ---
    'Aucun client sélectionné': 'No customer selected',
    'Ajouter un produit': 'Add item',
    'Montant reçu (F)': 'Amount received (F)',
    'Monnaie à rendre': 'Change due',
    'Espèces': 'Cash',
    'Mobile Money': 'Mobile Money',
    'Méthode de paiement': 'Payment method',
    'Créer la commande et imprimer le reçu': 'Create order and print receipt',
    'Sélectionner un client': 'Select customer',
    'Rechercher par nom ou téléphone': 'Search by name or phone',
    'Aucun client trouvé': 'No customer found',
    'Détails': 'Details',
    'Nouveau client': 'New customer',
    'Le montant reçu est insuffisant': 'Amount received is insufficient',
    'Client au comptoir': 'Walk-in customer',

    // --- Clients ---
    'Aucun client': 'No customers',
    'Supprimer le client': 'Delete customer',
    'Supprimer "{name}" ainsi que toutes ses commandes ?':
        'Delete "{name}" and all of their orders?',
    'Modifier le client': 'Edit customer',

    // --- Client (détail) ---
    'Historique des commandes': 'Order history',
    'Total dépensé': 'Total spent',
    'commande(s)': 'order(s)',

    // --- Produits / services ---
    'Modifier le produit': 'Edit service',
    'Nouveau produit': 'New service',
    'Prix (F)': 'Price (F)',
    'Mode de tarification': 'Pricing mode',
    'Catégorie': 'Category',
    'par pièce': 'per item',
    'par kg': 'per kg',
    'par set': 'per set',
    'forfait': 'flat rate',
    'Supprimer "{name}" ?': 'Delete "{name}"?',
    'Les services de base sont préchargés.':
        'Default services are preloaded.',

    // --- Reçu ---
    'Pressing & Blanchisserie': 'Laundry & Dry Cleaning',
    'Date de livraison': 'Delivery date',
    'Merci de votre confiance': 'Thank you for your trust',
    "Retour à l'accueil": 'Back to home',

    // --- Paramètres ---
    'Paramètres': 'Settings',
    'Achetez-moi un café': 'Buy me a coffee',
    "Si cette application vous est utile, vous pouvez me soutenir en m'offrant un café.":
        "If this application is useful to you, you can support me by buying me a coffee.",
    'Langue / Language': 'Language',
    'Sauvegarde et restauration': 'Backup and restore',
    'Sauvegarder la base de données': 'Back up database',
    'Exportez vos données vers un fichier': 'Export your data to a file',
    'Restaurer une sauvegarde': 'Restore a backup',
    'Importez un fichier de sauvegarde': 'Import a backup file',
    "Données d'exemple": 'Sample data',
    "Charger les dosages d'exemple": 'Load sample dosages',
    'Dosages produits pour les articles (détergent, adoucissant...)':
        'Product amounts per item (detergent, softener...)',
    'Supprimer tous les dosages': 'Delete all dosages',
    'Vide la liste des dosages par article': 'Clears all per-item dosages',
    'Sécurité': 'Security',
    'Changer le code PIN': 'Change PIN code',
    "Modifier le code d'accès admin": 'Change the admin access code',
    'Effacer toutes les données': 'Delete all data',
    'Supprimer toutes les commandes, clients, produits et données':
        'Delete all orders, customers, items and data',
    'À propos': 'About',
    'Base de données locale': 'Local database',
    'Toutes les données sont stockées localement':
        'All data is stored locally',
    'Base de données introuvable': 'Database not found',
    'Sauvegarde réussie ({size} Ko)': 'Backup successful ({size} KB)',
    'Restauration réussie': 'Restore successful',
    'Toutes les données ont été effacées': 'All data has been deleted',
    'Restaurer': 'Restore',
    'La restauration remplacera toutes les données actuelles. Voulez-vous continuer ?':
        'Restoring will replace all current data. Do you want to continue?',
    'Tout effacer': 'Delete everything',
    'Cette action supprimera définitivement toutes les commandes, clients, produits, dosages, matières premières, fournisseurs et données de préparation. Les services par défaut seront recréés.\n\nVoulez-vous continuer ?':
        'This will permanently delete all orders, customers, items, dosages, raw materials, suppliers and preparation data. Default services will be recreated.\n\nDo you want to continue?',
    "Dosages d'exemple chargés ({n} articles)":
        'Sample dosages loaded ({n} items)',
    'Les dosages sont déjà définis': 'Dosages are already defined',
    'Tous les dosages ont été supprimés': 'All dosages have been deleted',
    'Voulez-vous continuer ?': 'Do you want to continue?',
    'Tous les dosages par article seront supprimés. Voulez-vous continuer ?':
        'All per-item dosages will be deleted. Do you want to continue?',
    'Sélectionner une sauvegarde': 'Select a backup',
    'Langue enregistrée': 'Language saved',
    'Code PIN actuel': 'Current PIN',
    'Nouveau code PIN': 'New PIN',
    'Confirmer le nouveau code': 'Confirm new code',
    'Les nouveaux codes ne correspondent pas':
        'The new codes do not match',
    'Le code PIN doit avoir au moins 4 chiffres':
        'The PIN must have at least 4 digits',
    'Code PIN actuel incorrect': 'Current PIN is incorrect',
    'Code PIN modifié avec succès': 'PIN changed successfully',

    // --- Menu admin ---
    'Rapports': 'Reports',
    'Fournisseurs': 'Suppliers',
    'Matières Premières': 'Raw materials',
    'Dosages': 'Dosages',
    'Préparations': 'Preparations',
    'Manuel': 'Manual',
    'Verrouiller': 'Lock',
    'Sauvegarde': 'Backup',
    'Code admin': 'Admin code',
    'Entrez le code PIN': 'Enter PIN code',
    'Code PIN incorrect': 'Incorrect PIN code',
    'Session verrouillée': 'Session locked',
    'Valider': 'OK',
    "Manuel d'utilisation": 'User manual',
    'Manuel non trouvé. Voir le fichier docs/manuel_utilisateur.md':
        'Manual not found. See docs/manuel_utilisateur.md',

    // --- Inventory management ---
    'Valeur du stock': 'Stock value',
    'Dû aux fournisseurs': 'Due to suppliers',
    'Crédit fournisseurs': 'Supplier credit',
    'Mouvements': 'Movements',
    'Réapprovisionner': 'Restock',
    'Stock': 'Stock',
    'Opérateur Mobile Money': 'Mobile Money operator',
    'Numéro Mobile Money (+237)': 'Mobile Money number (+237)',
    'Référence transaction': 'Transaction reference',
    'Entrez un numéro Mobile Money valide':
        'Enter a valid Mobile Money number',
    'Paiement': 'Payment',
    'Référence': 'Reference',
    'Confirmer la préparation': 'Confirm preparation',
    'Marquer comme prêt consommera les matières premières selon les dosages définis.':
        'Marking as ready will consume raw materials according to defined recipes.',
    'Statut mis à jour': 'Status updated',
    'Aucun mouvement de stock': 'No stock movements',
    'Tout va bien': 'All good',
    'Aucune matière à réapprovisionner': 'No materials to restock',
    'À commander': 'To order',
    'Réapprovisionner ': 'Restock ',
    'Stock critique (0 = désactivé)': 'Critical stock (0 = disabled)',
    'Stock max (0 = désactivé)': 'Max stock (0 = disabled)',
    'Délai de livraison (jours)': 'Delivery lead time (days)',
    'Numéro de lot': 'Batch number',
    "Date d'expiration (JJ/MM/AAAA)": 'Expiry date (DD/MM/YYYY)',
    'Inventaire physique': 'Physical inventory',
    'Quantité réelle comptée': 'Actual quantity counted',
    "Valider l'inventaire": 'Validate inventory',
    'Historique': 'History',
  };
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['fr', 'en'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) =>
      SynchronousFuture(AppLocalizations(locale));

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

extension AppLocalizationsX on BuildContext {
  /// Traduit le texte français [fr] selon la langue courante.
  /// [enOverride] sert à lever les homonymies (ex: "Reçu").
  String tr(String fr, [String? enOverride]) {
    final loc = AppLocalizations.maybeOf(this);
    if (loc == null) return fr;
    return loc.tr(fr, enOverride);
  }
}
