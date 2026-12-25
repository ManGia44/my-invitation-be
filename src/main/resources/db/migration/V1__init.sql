-- M&Y: schema ban đầu (PostgreSQL 18)

create table users (
    id            uuid primary key default uuidv7(),
    email         varchar(255) not null,
    password_hash varchar(255) not null,
    full_name     varchar(120) not null,
    role          varchar(20)  not null default 'CUSTOMER'
                  check (role in ('CUSTOMER', 'ADMIN')),
    created_at    timestamptz  not null default now(),
    updated_at    timestamptz  not null default now()
);
create unique index ux_users_email on users (lower(email));

create table plans (
    id         uuid primary key default uuidv7(),
    code       varchar(30)  not null unique,
    name       varchar(100) not null,
    price_vnd  integer      not null check (price_vnd >= 0),
    features   jsonb        not null default '{}',
    active     boolean      not null default true
);

create table templates (
    id              uuid primary key default uuidv7(),
    code            varchar(50)  not null unique, -- khớp với component React ở FE
    name            varchar(120) not null,
    thumbnail_url   text,
    premium         boolean      not null default false,
    default_content jsonb        not null default '{}',
    active          boolean      not null default true,
    created_at      timestamptz  not null default now()
);

create table invitations (
    id           uuid primary key default uuidv7(),
    user_id      uuid        not null references users (id),
    template_id  uuid        not null references templates (id),
    plan_id      uuid        not null references plans (id),
    slug         varchar(80) not null unique,
    content      jsonb       not null default '{}', -- tên, ngày cưới, địa điểm, ảnh, màu...
    status       varchar(20) not null default 'DRAFT'
                 check (status in ('DRAFT', 'PUBLISHED', 'ARCHIVED')),
    published_at timestamptz,
    created_at   timestamptz not null default now(),
    updated_at   timestamptz not null default now()
);
create index ix_invitations_user on invitations (user_id);

create table orders (
    id            uuid primary key default uuidv7(),
    user_id       uuid        not null references users (id),
    invitation_id uuid        not null references invitations (id),
    plan_id       uuid        not null references plans (id),
    amount_vnd    integer     not null check (amount_vnd >= 0),
    status        varchar(20) not null default 'PENDING'
                  check (status in ('PENDING', 'PAID', 'CANCELLED')),
    payment_ref   varchar(100) unique,
    paid_at       timestamptz,
    created_at    timestamptz not null default now()
);
create index ix_orders_user on orders (user_id);
create index ix_orders_invitation on orders (invitation_id);

create table rsvps (
    id            uuid primary key default uuidv7(),
    invitation_id uuid         not null references invitations (id) on delete cascade,
    guest_name    varchar(120) not null,
    attending     boolean      not null,
    guest_count   integer      not null default 1 check (guest_count between 0 and 20),
    message       varchar(500),
    created_at    timestamptz  not null default now()
);
create index ix_rsvps_invitation on rsvps (invitation_id);

insert into plans (code, name, price_vnd, features) values
    ('FREE',    'Miễn phí', 0,      '{"watermark": true,  "album": false, "rsvp": false, "music": false}'),
    ('BASIC',   'Cơ bản',   199000, '{"watermark": false, "album": true,  "rsvp": true,  "music": false}'),
    ('PREMIUM', 'Cao cấp',  399000, '{"watermark": false, "album": true,  "rsvp": true,  "music": true}');
