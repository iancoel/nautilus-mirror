# Inputs

This subpackage, provides an interface to parse inputs files and to write them as files.

For each file, a pydantic model is implemented to represent it.
Moreover, `from_file`, allows to load a file with a custom parser and `as_file` allows to write it to a file with a custom writer.

The models implement checks to ensure the validity of the inputs.
