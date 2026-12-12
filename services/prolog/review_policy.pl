:- module(review_policy, [
    review_submission_decision/3
]).

/*
 * review_submission_decision(+Input, -Decision, -Reasons)
 *
 * The policy engine decides whether a submission may proceed to human
 * moderation. It does not publish reviews or determine whether statements
 * are objectively true.
 *
 * Expected Input dict:
 *   account_status: "active" | "suspended" | "closed"
 *   employment_verification: "verified" | "pending" | "unverified" |
 *                            "rejected" | "expired"
 *   content_screening: "clear" | "flagged"
 */

review_submission_decision(Input, blocked, [account_not_active]) :-
    get_dict(account_status, Input, AccountStatus),
    AccountStatus \== "active",
    !.

review_submission_decision(Input, needs_human_review, [content_flagged]) :-
    get_dict(content_screening, Input, "flagged"),
    !.

review_submission_decision(Input, eligible_for_moderation, []) :-
    get_dict(account_status, Input, "active"),
    get_dict(employment_verification, Input, "verified"),
    get_dict(content_screening, Input, "clear"),
    !.

review_submission_decision(Input, verification_required, [employment_verification_required]) :-
    get_dict(account_status, Input, "active"),
    get_dict(employment_verification, Input, Verification),
    memberchk(Verification, ["pending", "unverified", "rejected", "expired"]),
    !.

review_submission_decision(_, needs_human_review, [insufficient_policy_data]).
