# TODO - Intégration Orange Money (om_sdk)

## Étape 1
- [ ] Valider la configuration actuelle : `OMConfig.init` dans `lib/main.dart` (valeurs vides)

## Étape 2
- [ ] Modifier `lib/main.dart` pour démarrer en sandbox (`sandbox: true`) et mettre une configuration par défaut bloquante (pas d’identifiants)
- [ ] (Option) Ajouter un message explicite si le paiement est tenté sans identifiants

## Étape 3
- [ ] Vérifier compilation : `flutter pub get`
- [ ] Lancer `flutter run` et tester le parcours : réservation → paiement (sandbox)

## Étape 4 (plus tard)
- [ ] Remplacer `sandbox: true` par `false`
- [ ] Mettre les identifiants de production

