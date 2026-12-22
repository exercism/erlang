# Erlang exercise generator

The generator writes practice exercise test suites and student stubs from canonical data.
It uses each exercise's `.meta/tests.toml` to select test cases and `.meta/generator/tgen_<slug>.erl` to turn them into Erlang tests.

## Build and run

From the track root, build the generator with `make -C generator testgen`.
Use a Git checkout of `exercism/problem-specifications` beside the track checkout, or point `--spec-path` at its location.

```sh
./generator/testgen generate --spec-path ../problem-specifications hello-world
```

Omit the exercise slug to generate all exercises with both canonical data and a template.
The generator writes to the current track checkout by default.
Use `--path` to set the track checkout when running elsewhere and `--out-path` to write to another checkout with the corresponding exercise directories and `.meta/tests.toml` files.
Rebuild after editing a template.

## Write an exercise template

1. Edit `.meta/generator/tgen_<slug>.erl.template` in the exercise created by `bin/add-practice-exercise`.
   For an existing exercise, copy `defaults/exercise-generator.erl.template` there and replace `%{slug}` with the exercise slug.
2. Implement the `tgen` callbacks below, then remove the `.template` suffix and rebuild the generator.

### Callbacks

#### `tgen:revision/0`

Spec: `() -> pos_integer()`

When you initially create the module make this return `1`.
After that, every pull request changing the module should also increment the number by `1`.
It is the monotonically increasing version of this module.

#### `tgen:generate_test/2`

Spec: `(non_neg_integer(), exercise_json()) -> {ok, erl_syntax:syntax_tree() | [erl_syntax:syntax_tree()], [{string() | binary(), non_neg_integer()}]} } | ignore`

The first argument, usually called `N` has to be considered opaque.
It has to be passed to `tgen:to_test_name/2` as first argument to generate the testname.
The second argument is the current JSON blob.
Please refer to the actual JSON specification of the exercise.

#### `tgen:prepare_test_module/0` (Optional)

Spec: `prepare_test_module() -> {ok, [erl_syntax:syntax_tree()]}`

Can inject arbitrary code into the test module, eg. helper functions, macros, etc.

#### `tgen:prepare_tests/1` (Optional)

Spec: `prepare_tests([exercise_json()]) -> [exercise_json()]`

This callback is called with a list of the JSON as it got parsed.
Tt can be used to enrich the JSON with additional data or to filter some tests out, or even to change order of tests.
