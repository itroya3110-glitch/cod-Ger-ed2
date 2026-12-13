# Contrato de Datos — VetET (`T-DATOS`)

## Entidades Principales (Supabase Postgres + Drift Local)

1. **`clinics`**: `id`, `name`, `nit`, `phone`, `email`, `city`, `timezone`, `currency` (ej. `CLP`, `COP`), `logo_url`, `legal_footer`, `trial_ends_at`, `plan_status` (`trial`, `active`, `suspended`), `enabled_modules` (`jsonb`).
2. **`clinic_members`**: `id`, `clinic_id`, `user_id`, `role` (`super_admin`, `clinic_admin`, `veterinarian`, `reception`, `assistant`), `professional_license`, `is_active`.
3. **`tutors`**: `id`, `clinic_id`, `full_name`, `document_id`, `phone`, `email`, `updated_at`.
4. **`patients`**: `id`, `clinic_id`, `tutor_id`, `name`, `species` (`canino`, `felino`, `equino`, `bovino`, `otro`), `breed`, `sex`, `birth_date`, `weight_kg`, `alerts` (alergias/crónicas), `updated_at`.
5. **`vaccines`**: `id`, `clinic_id`, `patient_id`, `name`, `applied_at`, `next_due_at`, `batch_number`.
6. **`consultations`**: `id`, `clinic_id`, `patient_id`, `vet_user_id`, `specialty`, `status` (`draft`, `pending_sync`, `signed`), `folio` (`INF-AAAAMMDD-XXXX`), `motive`, `findings`, `weight_kg`, `diagnosis`, `diagnosis_type` (`presumptive`, `definitive`), `notes`, `diagram_species`, `diagram_strokes_json`, `photos_json`, `signature_path`, `signed_at`, `clarification_notes_json`.
7. **`consultation_items`**: `id`, `consultation_id`, `description`, `quantity`, `unit_price`.
8. **`sync_queue` (solo local Drift)**: `id`, `entity_type`, `entity_id`, `operation`, `payload_json`, `status` (`pending`, `syncing`, `failed`), `retry_count`, `created_at`, `updated_at`.

## Reglas RLS
- Toda tabla clínica (`tutors`, `patients`, `vaccines`, `consultations`, `consultation_items`) filtra estrictamente por `clinic_id` del usuario autenticado.
- `consultations` con `status = 'signed'` bloquea `UPDATE` de campos clínicos; solo permite `APPEND` en `clarification_notes_json`.
