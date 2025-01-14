from h5py import Dataset


def attach_scales(ds: Dataset, *scales: Dataset | tuple[Dataset, ...]):
    """Attach to a dataset its scales."""
    for i, scale in enumerate(scales):
        if isinstance(scale, Dataset):
            scale = [scale, ]

        for s in scale:
            ds.dims[i].attach_scale(s)
            ds.dims[i].label = s.name[1:]
