# ODEPACK

The files are obtained from [ODEPACK Software](https://computing.llnl.gov/projects/odepack/software)

## Possible dependencies

The [summary document](https://computing.llnl.gov/sites/default/files/opkd-sum.txt) specify that [opkda2.f90](opkda2.f90) 
implement function that can be replaced by the following libraries for possible better performance.

- [ ] [LINPACK](https://www.netlib.org/linpack/): DGEFA, DGESL, DGBFA, DGBSL
- [ ] [BLAS](https://www.netlib.org/blas/): DAXPY, DCOPY, DDOT, DSCAL, DNRM2, IDAMAX
- [ ] [SLATEC](https://www.netlib.org/slatec/): XERRWD, XSETUN, XSETF, IXSAV, IUMACH

## Intel MKL

`MKL` could be used to replace `BLAS` py passing `-DBLA_VENDOR=Intel10_64lp` to cmake.

