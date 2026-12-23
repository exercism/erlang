# Exercism Erlang Track

Exercism exercises in Erlang

## Contributing guide

For general information about how exercism works, please see the [contributing guide](https://github.com/exercism/x-api/blob/master/CONTRIBUTING.md#the-exercise-data).

If you create “claiming” PRs with obviously unfinished code, please provide an estimate in the PR description when you will continue to work on the PR or you think it will be finished.

### Setting up your system for local development on the track

Please make sure you have installed erlang/OTP and `rebar3` as described on [Installing Erlang](https://exercism.org/docs/tracks/erlang/installation) or `docs/INSTALLATION.md` in this repository.
Also run `bin/fetch-configlet` to download the JSON-checker.

Please make sure you use one of the releases of erlang/OTP as specified in `.github/workflows/main.yml` (see the `jobs.test_erlang.strategy.matrix.otp` key), as these are the ones officially tested and supported by this track.

Feel free to use any feature that was introduced in the oldest version of the range, while also avoiding everything that has been removed or deprecated in the newest one.

### Implementing an exercise

When there is a mention of "slug-name", it refers to the slug as used on exercism URLs.
In contrast, "erlangified_slug_name" is the slug-name with all dashes (`-`) replaced by underscores (`_`) to make the name compatible with Erlang syntax.

With `jq` and configlet installed, run `bin/add-practice-exercise <slug-name>`.
The script adds the exercise to `config.json` and creates the starting exercise files in
`exercises/practice/<slug-name>`.

1. Edit the scaffolded `.meta/generator/tgen_<slug-name>.erl.template` and generate the test suite. See the [exercise generator](generator/README.md) for details.
2. Edit `src/<erlangified_slug_name>.erl` to provide the starting stub.
3. Implement the example solution in `.meta/example.erl`.
4. Run `rebar3 eunit` from the exercise directory to test the example solution against the generated tests.


You may add further tests, as long as they do not violate canonical data and add value to the exercise or are necessary for erlang specific things.

Also please make sure to add a `HINTS.md` with some hints for the
students if the exercise becomes tricky or might not be obvious.

```erl
-module(<test module name>).

-include_lib("erl_exercism/include/exercism.hrl").
-include_lib("eunit/include/eunit.hrl").
```

You will need to add entry for the exercise in the track's `config.json` file, which you will find in the respository's root directory (two levels up).
For details see [Exercise configuration](https://github.com/exercism/docs/blob/master/language-tracks/configuration/exercises.md).

### Before pushing

Please make sure, that all tests pass by running `_test/check-exercises.escript`.
On windows you might need to call `escript _test/check-exercises.escript`.
Also a run of `bin/configlet lint` should pass without error message.

Both programs will be run on CI and a merge is unlikely if tests fail.
