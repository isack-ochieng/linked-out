:- begin_tests(review_policy).

:- use_module(review_policy).

test(verified_submission_can_enter_moderation) :-
    Input = _{
        account_status: "active",
        employment_verification: "verified",
        content_screening: "clear"
    },
    review_submission_decision(Input, Decision, Reasons),
    assertion(Decision == eligible_for_moderation),
    assertion(Reasons == []).

test(suspended_account_is_blocked) :-
    Input = _{
        account_status: "suspended",
        employment_verification: "verified",
        content_screening: "clear"
    },
    review_submission_decision(Input, Decision, Reasons),
    assertion(Decision == blocked),
    assertion(Reasons == [account_not_active]).

test(closed_account_is_blocked) :-
    Input = _{
        account_status: "closed",
        employment_verification: "verified",
        content_screening: "clear"
    },
    review_submission_decision(Input, Decision, Reasons),
    assertion(Decision == blocked),
    assertion(Reasons == [account_not_active]).

test(flagged_content_requires_human_review) :-
    Input = _{
        account_status: "active",
        employment_verification: "verified",
        content_screening: "flagged"
    },
    review_submission_decision(Input, Decision, Reasons),
    assertion(Decision == needs_human_review),
    assertion(Reasons == [content_flagged]).

test(pending_employment_requires_verification) :-
    Input = _{
        account_status: "active",
        employment_verification: "pending",
        content_screening: "clear"
    },
    review_submission_decision(Input, Decision, Reasons),
    assertion(Decision == verification_required),
    assertion(Reasons == [employment_verification_required]).

test(incomplete_input_fails_closed) :-
    review_submission_decision(_{}, Decision, Reasons),
    assertion(Decision == needs_human_review),
    assertion(Reasons == [insufficient_policy_data]).

:- end_tests(review_policy).
