extends RefCounted
## Assertion helper for headless SceneTree tests.
## Every failed check emits an error and terminates the test process with exit code 1.

static func check(tree: SceneTree, condition: bool, message: String) -> bool:
    if condition:
        return true
    push_error(message)
    tree.quit(1)
    return false
