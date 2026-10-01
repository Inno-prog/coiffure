-- ============================================================
-- Migration 004 : Paiement en espèces
-- ============================================================
-- Aucune API de paiement mobile n'est encore disponible.
-- Le client réserve SANS payer, puis règle en espèces à la fin
-- de la prestation. On ajoute donc les colonnes de suivi du
-- règlement, sans jamais demander de paiement en ligne.
--
-- Idempotent : peut être rejoué sans erreur.
-- ============================================================

-- 1) Colonnes de paiement sur les rendez-vous
ALTER TABLE public.appointments
  ADD COLUMN IF NOT EXISTS payment_method TEXT NOT NULL DEFAULT 'cash',
  ADD COLUMN IF NOT EXISTS is_paid BOOLEAN NOT NULL DEFAULT FALSE,
  ADD COLUMN IF NOT EXISTS paid_at TIMESTAMPTZ;

-- 2) Contrainte : seule valeur gérée pour l'instant
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'appointments_payment_method_check'
  ) THEN
    ALTER TABLE public.appointments
      ADD CONSTRAINT appointments_payment_method_check
      CHECK (payment_method IN ('cash'));
  END IF;
END $$;

-- 3) Cohérence : is_paid <=> paid_at
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conname = 'appointments_paid_at_consistency'
  ) THEN
    ALTER TABLE public.appointments
      ADD CONSTRAINT appointments_paid_at_consistency
      CHECK ((is_paid AND paid_at IS NOT NULL) OR (NOT is_paid AND paid_at IS NULL));
  END IF;
END $$;

-- 4) Index pour le tableau de bord du coiffeur (rendez-vous non réglés)
CREATE INDEX IF NOT EXISTS idx_appointments_unpaid
  ON public.appointments(barber_id, is_paid)
  WHERE is_paid = FALSE;

-- 5) Commentaire de documentation
COMMENT ON COLUMN public.appointments.payment_method IS
  'Moyen de paiement. Seul ''cash'' est géré : réservation sans paiement en ligne, règlement en espèces sur place.';
COMMENT ON COLUMN public.appointments.is_paid IS
  'Mis à true par le coiffeur lorsque le règlement en espèces est encaissé.';
COMMENT ON COLUMN public.appointments.paid_at IS
  'Horodatage de l''encaissement en espèces.';
