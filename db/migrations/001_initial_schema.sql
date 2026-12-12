-- Linkeout initial relational schema.
-- Employment verification evidence is stored in private object storage;
-- this database keeps only a protected evidence reference.

CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT NOT NULL UNIQUE,
    username TEXT NOT NULL UNIQUE,
    account_status TEXT NOT NULL DEFAULT 'active'
        CHECK (account_status IN ('active', 'suspended', 'closed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE companies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    normalized_name TEXT NOT NULL UNIQUE,
    website TEXT,
    industry TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE employment_claims (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    company_id UUID NOT NULL REFERENCES companies(id) ON DELETE RESTRICT,
    role_title TEXT NOT NULL,
    employment_type TEXT NOT NULL
        CHECK (employment_type IN ('full_time', 'part_time', 'contract', 'internship', 'temporary', 'other')),
    started_on DATE,
    ended_on DATE,
    is_current BOOLEAN NOT NULL DEFAULT false,
    verification_status TEXT NOT NULL DEFAULT 'pending'
        CHECK (verification_status IN ('pending', 'verified', 'rejected', 'expired')),
    verification_method TEXT,
    private_evidence_ref TEXT,
    verified_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    CHECK (ended_on IS NULL OR started_on IS NULL OR ended_on >= started_on),
    CHECK (NOT is_current OR ended_on IS NULL),
    UNIQUE (id, user_id, company_id)
);

CREATE INDEX employment_claims_company_idx ON employment_claims(company_id);
CREATE INDEX employment_claims_user_idx ON employment_claims(user_id);

CREATE TABLE reviews (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    employment_claim_id UUID NOT NULL,
    company_id UUID NOT NULL,
    author_user_id UUID NOT NULL,
    headline TEXT NOT NULL CHECK (length(headline) BETWEEN 5 AND 160),
    body TEXT NOT NULL CHECK (length(body) BETWEEN 40 AND 12000),
    overall_rating NUMERIC(2,1) NOT NULL CHECK (overall_rating BETWEEN 1.0 AND 5.0),
    public_identity_mode TEXT NOT NULL DEFAULT 'anonymous'
        CHECK (public_identity_mode IN ('anonymous', 'pseudonymous', 'attributed')),
    publication_status TEXT NOT NULL DEFAULT 'pending_verification'
        CHECK (publication_status IN ('draft', 'pending_verification', 'pending_moderation', 'published', 'rejected', 'withdrawn')),
    published_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    FOREIGN KEY (employment_claim_id, author_user_id, company_id)
        REFERENCES employment_claims(id, user_id, company_id)
        ON DELETE RESTRICT
);

CREATE INDEX reviews_company_status_created_idx
    ON reviews(company_id, publication_status, created_at DESC);

CREATE TABLE review_ratings (
    review_id UUID NOT NULL REFERENCES reviews(id) ON DELETE CASCADE,
    dimension TEXT NOT NULL
        CHECK (dimension IN ('management', 'compensation', 'work_life_balance', 'career_growth', 'culture', 'workload')),
    rating NUMERIC(2,1) NOT NULL CHECK (rating BETWEEN 1.0 AND 5.0),
    PRIMARY KEY (review_id, dimension)
);

CREATE TABLE company_responses (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    review_id UUID NOT NULL UNIQUE REFERENCES reviews(id) ON DELETE RESTRICT,
    responder_user_id UUID NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
    body TEXT NOT NULL CHECK (length(body) BETWEEN 20 AND 6000),
    status TEXT NOT NULL DEFAULT 'pending_moderation'
        CHECK (status IN ('pending_moderation', 'published', 'rejected', 'withdrawn')),
    published_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE review_reports (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    review_id UUID NOT NULL REFERENCES reviews(id) ON DELETE RESTRICT,
    reporter_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    reason_code TEXT NOT NULL
        CHECK (reason_code IN ('personal_data', 'harassment', 'false_information', 'conflict_of_interest', 'spam', 'other')),
    details TEXT,
    status TEXT NOT NULL DEFAULT 'open'
        CHECK (status IN ('open', 'under_review', 'actioned', 'dismissed')),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    resolved_at TIMESTAMPTZ
);

CREATE INDEX review_reports_status_created_idx ON review_reports(status, created_at);

CREATE TABLE moderation_events (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    review_id UUID NOT NULL REFERENCES reviews(id) ON DELETE RESTRICT,
    actor_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
    action TEXT NOT NULL
        CHECK (action IN ('submitted', 'held', 'approved', 'rejected', 'edited', 'reported', 'appealed', 'withdrawn')),
    reason_code TEXT,
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX moderation_events_review_created_idx
    ON moderation_events(review_id, created_at);

CREATE FUNCTION set_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$;

CREATE TRIGGER users_set_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER companies_set_updated_at
    BEFORE UPDATE ON companies
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER employment_claims_set_updated_at
    BEFORE UPDATE ON employment_claims
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER reviews_set_updated_at
    BEFORE UPDATE ON reviews
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER company_responses_set_updated_at
    BEFORE UPDATE ON company_responses
    FOR EACH ROW EXECUTE FUNCTION set_updated_at();
