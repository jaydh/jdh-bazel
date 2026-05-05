"""Rules to handle tailwindcss."""

SrcsInfo = provider(
    doc = "SrcsInfo contains source files for a target",
    fields = {
        "srcs": "depset of source files",
    },
)

def _srcs_aspect_impl(target, ctx):
    if target.label.workspace_root:
        return []
    srcs = []
    if hasattr(ctx.rule.attr, "srcs"):
        for src in ctx.rule.attr.srcs:
            srcs.append(src.files)
    if hasattr(ctx.rule.attr, "deps"):
        for dep in ctx.rule.attr.deps:
            if SrcsInfo in dep:
                srcs.append(dep[SrcsInfo].srcs)
    return [SrcsInfo(srcs = depset(transitive = srcs))]

_srcs_aspect = aspect(
    implementation = _srcs_aspect_impl,
    attr_aspects = ["deps"],
)

def _impl(ctx):
    f = ctx.actions.declare_file("%s.css" % ctx.label.name)
    si = ctx.attr.target[SrcsInfo]
    ctx.actions.run(
        outputs = [f],
        inputs = depset([ctx.file.src, ctx.file.tailwind_config], transitive = [si.srcs]),
        executable = ctx.file.binary,
        arguments = [
            "--input",
            ctx.file.src.path,
            "--output",
            f.path,
            "-m",
        ],
        mnemonic = "TailwindCSS",
    )
    return [DefaultInfo(
        files = depset([f]),
    )]

tailwindcss = rule(
    implementation = _impl,
    attrs = {
        "src": attr.label(
            allow_single_file = [".css"],
            mandatory = True,
        ),
        "target": attr.label(
            mandatory = True,
            aspects = [_srcs_aspect],
        ),
        "binary": attr.label(
            mandatory = True,
            allow_single_file = True,
            cfg = "exec",
        ),
        # Each project provides its own tailwind.config.js at the repo root.
        "tailwind_config": attr.label(
            mandatory = True,
            allow_single_file = True,
        ),
    },
)
