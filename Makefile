API_DIR := services/c-api
POLICY_DIR := services/prolog

.PHONY: api-build api-run policy-test policy-run

api-build:
	cmake -S $(API_DIR) -B $(API_DIR)/build
	cmake --build $(API_DIR)/build

api-run: api-build
	./$(API_DIR)/build/linkeout-api

policy-test:
	cd $(POLICY_DIR) && swipl -q -s review_policy_tests.pl -g run_tests -t halt

policy-run:
	cd $(POLICY_DIR) && swipl -q -s server.pl -- 8081
