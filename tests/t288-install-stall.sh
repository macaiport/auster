# T288 (docs/phase-4.md, "The second Mac installed from nothing": one stall of two minutes ended the install): a model's
# download that is too slow for two minutes (curl's 28) is taken up again where it stopped, twice, each time said; one
# that stalls a third time stops as before, at exit 5, with how to resume. A download cut otherwise (56) is not taken up
# again, as before (T138, T283). Then a stall and a whole answer: installed. Mutants: tests/mutants/T288a (never taken up
# again), T288b (taken up again five times).
. "$TESTS/lib.sh"
. "$TESTS/helpers.sh"
. "$TESTS/install-helpers.sh"
install_env
model=https://cdn.example.test/a
gets() { requests cdn.example.test | grep -c "^GET $model$"; }
fresh() { : > "$STUB_LOG"; rm -rf "$STUB_CURL_DIR/requests"; route_drop "$model"; curl_route GET "$model" "$1" "$FX/models/standin-a.gguf"; }

fresh 'exit:28:500'
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 5 "stalled three times: exit 5"
same "$(gets)" 3 "  ...after three tries, not more"
same "$(grep -c '^The download was too slow for two minutes' "$W/out")" 2 "  ...each stall but the last said"
says "The download was too slow for two minutes, at 500 bytes of 3,400 bytes, so it goes on from there." "  ...with how far it was"
says "The download was too slow for two minutes, at 1,000 bytes of 3,400 bytes, so it goes on from there." "  ...each time from where it stopped"
says "at 1,500 bytes of 3,400 bytes. To resume it, paste the line again." "  ...and then how to resume it"

fresh 'exit:56:500'
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 5 "cut by the network (56): exit 5"
same "$(gets)" 1 "  ...not taken up again"

fresh 'exit:28:1000,200'
run_install $'no\nyes\nipad\n' "$IR"
same "$RC" 0 "a stall, then the rest: installed"
same "$(gets)" 2 "  ...the model asked for twice"
says "The download was too slow for two minutes, at 3,000 bytes of 3,400 bytes, so it goes on from there." "  ...the stall said"
unlink "$W/tty" 2>/dev/null
done_
