:- use_module(library(http/thread_httpd)).
:- use_module(library(http/http_dispatch)).
:- use_module(library(http/http_json)).
:- use_module(review_policy).

:- http_handler(root(health), health_handler, [method(get)]).
:- http_handler(
    root('v1/policies/review-submission'),
    review_submission_handler,
    [method(post)]
).

:- initialization(main, main).

health_handler(_Request) :-
    reply_json_dict(_{
        service: "linkeout-policy",
        status: "ok",
        language: "Prolog"
    }).

review_submission_handler(Request) :-
    (   catch(http_read_json_dict(Request, Input), _Error, fail)
    ->  (   is_dict(Input)
        ->  review_submission_decision(Input, Decision, Reasons),
            reply_json_dict(_{
                decision: Decision,
                reasons: Reasons
            })
        ;   reply_json_dict(
                _{error: "invalid_request", message: "The request body must be a JSON object."},
                [status(400)]
            )
        )
    ;   reply_json_dict(
            _{error: "invalid_json", message: "A valid JSON object is required."},
            [status(400)]
        )
    ).

main(Argv) :-
    (   Argv = [PortText|_],
        atom_number(PortText, Port),
        between(1, 65535, Port)
    ->  true
    ;   Port = 8081
    ),
    http_server(http_dispatch, [port(Port)]),
    format("Linkeout Prolog policy service listening on http://localhost:~w~n", [Port]),
    thread_get_message(_).
