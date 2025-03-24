import argparse
from pathlib import Path
from typing import Final, Literal, get_args

from sqlalchemy import Engine, Enum, ForeignKey, Index, String, create_engine, event, select
from sqlalchemy.orm import DeclarativeBase, Mapped, Session, mapped_column

from nautilus_scripts.serial._config.line_format_input import reaction_format_full  # noqa
from nautilus_scripts.serial._config.line_format_input import species_format  # noqa
from nautilus_scripts.serial._utils import read_fortran_lines  # noqa


Kind = Literal['gas', 'grain', 'photon', 'cr', 'crp']
KindReaction = Literal['gas', 'grain']

fix_unique_surface_parameter: bool = True


class Base(DeclarativeBase):
    pass


class Species(Base):
    __tablename__ = 'species'

    name: Mapped[str] = mapped_column(String(11), primary_key=True)
    kind: Mapped[Kind] = mapped_column(
        Enum(
            *get_args(Kind),
            name='kind',
            create_constraint=True,
            validate_strings=True,
        ),
        index=True,
    )

    def __repr__(self) -> str:
        return f'Species(name={self.name}, kind={self.kind})'


class Composition(Base):
    __tablename__ = 'compositions'

    name: Mapped[str] = mapped_column(
        ForeignKey(Species.name, ondelete='CASCADE'), primary_key=True
    )

    Electron: Mapped[int] = mapped_column(default=0)
    H: Mapped[int] = mapped_column(default=0)
    He: Mapped[int] = mapped_column(default=0)
    C: Mapped[int] = mapped_column(default=0)
    N: Mapped[int] = mapped_column(default=0)
    O: Mapped[int] = mapped_column(default=0)
    Si: Mapped[int] = mapped_column(default=0)
    S: Mapped[int] = mapped_column(default=0)
    Fe: Mapped[int] = mapped_column(default=0)
    Na: Mapped[int] = mapped_column(default=0)
    Mg: Mapped[int] = mapped_column(default=0)
    Cl: Mapped[int] = mapped_column(default=0)
    P: Mapped[int] = mapped_column(default=0)
    F: Mapped[int] = mapped_column(default=0)


class Reaction(Base):
    __tablename__ = 'reactions'
    __table_args__ = (
        Index(
            'compounds_idx',
            'reactant_0',
            'reactant_1',
            'reactant_2',
            'product_0',
            'product_1',
            'product_2',
            'product_3',
        ),
    )

    kind: Mapped[KindReaction] = mapped_column(
        Enum(
            *get_args(KindReaction),
            name='kind',
            create_constraint=True,
            validate_strings=True,
        ),
        index=True,
    )

    reactant_0: Mapped[str] = mapped_column(
        ForeignKey(Species.name, ondelete='CASCADE')
    )
    reactant_1: Mapped[str] = mapped_column(
        ForeignKey(Species.name, ondelete='CASCADE'), default=None, nullable=True
    )
    reactant_2: Mapped[str] = mapped_column(
        ForeignKey(Species.name, ondelete='CASCADE'), default=None, nullable=True
    )

    product_0: Mapped[str] = mapped_column(ForeignKey(Species.name, ondelete='CASCADE'))
    product_1: Mapped[str] = mapped_column(
        ForeignKey(Species.name, ondelete='CASCADE'), default=None, nullable=True
    )
    product_2: Mapped[str] = mapped_column(
        ForeignKey(Species.name, ondelete='CASCADE'), default=None, nullable=True
    )
    product_3: Mapped[str] = mapped_column(
        ForeignKey(Species.name, ondelete='CASCADE'), default=None, nullable=True
    )
    product_4: Mapped[str] = mapped_column(
        ForeignKey(Species.name, ondelete='CASCADE'), default=None, nullable=True
    )

    A: Mapped[float] = mapped_column()
    B: Mapped[float] = mapped_column(default=0)
    C: Mapped[float] = mapped_column(default=0)

    itype: Mapped[int] = mapped_column()

    Tmin: Mapped[int] = mapped_column(default=-9999, primary_key=True)
    Tmax: Mapped[int] = mapped_column(default=9999, primary_key=True)

    formula: Mapped[int] = mapped_column()

    id: Mapped[int] = mapped_column(primary_key=True)
    kida_status: Mapped[int] = mapped_column()
    kida_sub_id: Mapped[int] = mapped_column()


class SurfaceRate(Base):
    __tablename__ = 'surface_rates'

    name: Mapped[str] = mapped_column(
        ForeignKey(Species.name, ondelete='CASCADE'), primary_key=True
    )

    mmh: Mapped[int] = mapped_column(name='m/mH')
    ed: Mapped[float] = mapped_column(
        name='ED(K)', primary_key=fix_unique_surface_parameter
    )
    eb: Mapped[float] = mapped_column(name='Eb(K)')

    dhf: Mapped[float] = mapped_column(name='DHF(kcal/mol)')

    reference: Mapped[str] = mapped_column(default=None, nullable=True)


@event.listens_for(Species, 'before_insert')
@event.listens_for(Species, 'before_update')
def species_strip_name(mapper, connection, target: Species):
    """Due to fortran reading whitespaces, strip them."""
    if target.name:
        value = target.name.rstrip()

        target.name = value if value != '' else None


@event.listens_for(Reaction, 'before_insert')
@event.listens_for(Reaction, 'before_update')
def reactions_strip_compound(mapper, connection, target: Reaction):
    """Due to fortran reading whitespaces, strip them.
    Apply
    """
    for col in target.__class__.__table__.columns:  # noqa
        if col.name.startswith('reactant_') or col.name.startswith('product_'):
            value = target.__getattribute__(col.name).rstrip()

            target.__setattr__(col.name, value if value != '' else None)


@event.listens_for(Reaction, 'before_insert')
def check_overlap(mapper, connection, target):
    # Query for existing reactions with the same reaction_id using the connection
    query = f"""
    SELECT Tmin, Tmax
    FROM reactions
    WHERE id = :reaction_id
    """

    stmt = select(Reaction.Tmin, Reaction.Tmax).where(Reaction.id == target.id)

    result = connection.execute(stmt).fetchall()

    # Check for overlap with the new range
    for Tmin, Tmax in result:
        if not (target.Tmax < Tmin or target.Tmin > Tmax):
            raise ValueError(
                f'Temperature range ({target.Tmin}, {target.Tmax}) overlaps with an existing range '
                f"({Tmin}, {Tmax}) for reaction_id '{target.reaction_id}'."
            )


@event.listens_for(SurfaceRate, 'before_insert')
@event.listens_for(SurfaceRate, 'before_update')
def surface_rates_strip_name(mapper, connection, target: SurfaceRate):
    """Due to fortran reading whitespaces, strip them."""
    if target.name:
        value = target.name.rstrip().lstrip()
        target.name = value if value != '' else None

    if target.reference:
        value = target.reference.rstrip().lstrip()
        target.reference = value if value != '' else None


def load_data(engine: Engine, dir: Path, empty: bool):
    base_mol: list[str] = [
        'Electron',
        'H',
        'He',
        'C',
        'N',
        'O',
        'Si',
        'S',
        'Fe',
        'Na',
        'Mg',
        'Cl',
        'P',
        'F',
    ]

    def load_species(kind: Kind, key: str):
        """Load data from gas or grain."""
        with Session(engine) as session:
            with open(dir / key, 'r') as file:
                for line in read_fortran_lines(file):
                    entry = species_format.read(line)

                    mol = Species(name=entry[0], kind=kind)
                    compo = Composition(name=entry[0], **dict(zip(base_mol, entry[1:])))

                    session.add(mol)
                    session.add(compo)

            session.commit()

    def load_reactions(kind: KindReaction, key: str):
        MAX_PRODUCTS: Final[int] = 5
        MAX_REACTANTS: Final[int] = 3
        MAX_COMPOUNDS: Final[int] = MAX_REACTANTS + MAX_PRODUCTS

        reactant_keys = [f'reactant_{i}' for i in range(MAX_REACTANTS)]
        product_keys = [f'product_{i}' for i in range(MAX_PRODUCTS)]
        other_keys = [
            'A',
            'B',
            'C',
            'itype',
            'Tmin',
            'Tmax',
            'formula',
            'id',
            'kida_status',
            'kida_sub_id',
        ]

        with Session(engine) as session:
            with open(dir / key, 'r') as file:
                for line in read_fortran_lines(file):
                    l = reaction_format_full.read(line)

                    reaction = Reaction(
                        kind=kind,
                        **dict(zip(reactant_keys, l[0:MAX_REACTANTS])),
                        **dict(zip(product_keys, l[MAX_REACTANTS:MAX_COMPOUNDS])),
                        **dict(
                            zip(
                                other_keys,
                                l[MAX_COMPOUNDS : MAX_COMPOUNDS + len(other_keys)],
                            )
                        ),
                    )

                    session.add(reaction)

                session.commit()

    def load_surface_rates(key: str):
        from fortranformat import FortranRecordReader

        fmt = FortranRecordReader('(A11,I4,F9.0,F6.0,A28,1X,F8.2)')

        with Session(engine) as session:
            with open(dir / key, 'r') as file:
                for line in read_fortran_lines(file):
                    entry = fmt.read(line)

                    surface_rate = SurfaceRate(
                        name=entry[0],
                        mmh=entry[1],
                        ed=entry[2],
                        eb=entry[3],
                        reference=entry[4],
                        dhf=entry[5],
                    )
                    session.add(surface_rate)
                    session.commit()

    # Register custom species.
    with Session(engine) as session:
        photon = Species(name='Photon', kind='photon')
        cr = Species(name='CR', kind='cr')
        crp = Species(name='CRP', kind='crp')

        session.add_all([photon, cr, crp])
        session.commit()

    if empty is False:
        load_species(kind='gas', key='gas_species.in')
        load_species(kind='grain', key='grain_species.in')

        load_reactions(kind='gas', key='gas_reactions.in')
        load_reactions(kind='grain', key='grain_reactions.in')

        load_surface_rates(key='surface_parameters.in')


def migrate(input: Path, filename: Path | str, empty: bool = False):
    engine = create_engine(
        f'sqlite:///{filename}',
    )
    Base.metadata.drop_all(engine)
    Base.metadata.create_all(engine)

    load_data(engine=engine, dir=input, empty=empty)


def main():
    parser = argparse.ArgumentParser()

    parser.add_argument('input', type=Path, help='Simulation directory.')

    parser.add_argument('filename', type=Path, help='Name for the hdf5 file.')

    parser.add_argument('--empty', action='store_true', help='Only create structure.')

    args = parser.parse_args()

    input: Path = args.input
    filename: Path = args.filename
    empty: bool = args.empty

    migrate(input=input, filename=filename, empty=empty)


if __name__ == '__main__':
    main()
