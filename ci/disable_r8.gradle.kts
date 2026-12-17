
tasks.whenTaskAdded {
    if (name.startsWith("minifyReleaseWithR8")) {
        enabled = false
    }
}
