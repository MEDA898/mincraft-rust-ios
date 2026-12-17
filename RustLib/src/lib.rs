use std::os::raw::c_int;

const WX: usize = 32;
const WY: usize = 16;
const WZ: usize = 32;

#[repr(C)]
struct Player {
    x: f32, y: f32, z: f32,
    vy: f32,
    yaw: f32, pitch: f32,
    on_ground: bool,
    sneak: bool,
    sprint: bool,
    mx: f32, mz: f32,
    break_active: bool,
    break_timer: f32,
    hold_delay: f32,
    place_req: u32,
    last_place_req: u32,
    selected_block: u8,
    target_x: i32, target_y: i32, target_z: i32,
    target_nx: i32, target_ny: i32, target_nz: i32,
    has_target: bool,
}

impl Player {
    const fn new() -> Self {
        Self {
            x: 16.0, y: 8.0, z: 16.0, vy: 0.0, yaw: 0.5, pitch: -0.2,
            on_ground: false, sneak: false, sprint: false,
            mx: 0.0, mz: 0.0,
            break_active: false, break_timer: 0.0, hold_delay: 0.42,
            place_req: 0, last_place_req: 0, selected_block: 3,
            target_x: 0, target_y: 0, target_z: 0,
            target_nx: 0, target_ny: 1, target_nz: 0,
            has_target: false,
        }
    }
}

static mut WORLD: [u8; WX * WY * WZ] = [0; WX * WY * WZ];
static mut PLAYER: Player = Player::new();
static mut INITIALIZED: bool = false;

#[inline]
fn idx(x: usize, y: usize, z: usize) -> usize {
    (y * WZ + z) * WX + x
}

#[inline]
fn get_block(x: i32, y: i32, z: i32) -> u8 {
    if x < 0 || y < 0 || z < 0 || x >= WX as i32 || y >= WY as i32 || z >= WZ as i32 {
        return 0;
    }
    unsafe { WORLD[idx(x as usize, y as usize, z as usize)] }
}

#[inline]
fn set_block(x: i32, y: i32, z: i32, v: u8) {
    if x < 0 || y < 0 || z < 0 || x >= WX as i32 || y >= WY as i32 || z >= WZ as i32 {
        return;
    }
    unsafe { WORLD[idx(x as usize, y as usize, z as usize)] = v; }
}

fn generate_world() {
    unsafe {
        for i in 0..WORLD.len() { WORLD[i] = 0; }
    }
    for x in 0..WX {
        for z in 0..WZ {
            let fx = x as f32;
            let fz = z as f32;
            let h = 5.0
                + (fx * 0.25).sin() * 1.6
                + (fz * 0.22).cos() * 1.4
                + ((fx + fz) * 0.15).sin() * 1.2;
            let height = h.max(2.0).min((WY as f32 - 4.0)) as usize;
            for y in 0..=height {
                let b = if y == height {
                    1 // grass
                } else if y >= height.saturating_sub(2) {
                    2 // dirt
                } else {
                    3 // stone
                };
                set_block(x as i32, y as i32, z as i32, b);
            }
            // Деревья
            if x % 7 == 2 && z % 7 == 3 && height < WY - 5 {
                let th = height + 4;
                for y in (height + 1)..=th {
                    set_block(x as i32, y as i32, z as i32, 4);
                }
                for dx in -2..=2 {
                    for dz in -2..=2 {
                        for dy in 0..=2 {
                            if dx.abs() + dz.abs() + dy <= 3 {
                                if get_block(x as i32 + dx, th as i32 + dy - 1, z as i32 + dz) == 0 {
                                    set_block(x as i32 + dx, th as i32 + dy - 1, z as i32 + dz, 5);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    unsafe {
        PLAYER.x = 16.0;
        PLAYER.z = 16.0;
        PLAYER.y = 14.0;
        PLAYER.vy = 0.0;
        PLAYER.yaw = 0.4;
        PLAYER.pitch = -0.25;
        PLAYER.on_ground = false;
    }
}

#[no_mangle]
pub extern "C" fn voxel_init() {
    generate_world();
    unsafe { INITIALIZED = true; }
}

#[no_mangle]
pub extern "C" fn voxel_reset_world() {
    generate_world();
}

#[no_mangle]
pub extern "C" fn voxel_set_input(
    mx: f32, mz: f32,
    look_dx: f32, look_dy: f32,
    jump: bool, sneak: bool, sprint: bool
) {
    unsafe {
        let p = &mut *std::ptr::addr_of_mut!(PLAYER);
        p.mx = mx.clamp(-1.0, 1.0);
        p.mz = mz.clamp(-1.0, 1.0);
        p.yaw -= look_dx * 0.01;
        p.pitch = (p.pitch - look_dy * 0.01).clamp(-1.45, 1.45);
        p.sneak = sneak;
        p.sprint = sprint;
        if jump && p.on_ground {
            p.vy = 6.8;
            p.on_ground = false;
        }
    }
}

#[no_mangle]
pub extern "C" fn voxel_set_actions(
    break_active: bool,
    place_once: bool,
    hold_delay_ms: u32
) {
    unsafe {
        let p = &mut *std::ptr::addr_of_mut!(PLAYER);
        p.break_active = break_active;
        p.hold_delay = (hold_delay_ms as f32 / 1000.0).max(0.05);
        if !break_active {
            p.break_timer = 0.0;
        }
        if place_once {
            p.place_req = p.place_req.wrapping_add(1);
        }
    }
}

#[no_mangle]
pub extern "C" fn voxel_select_block(b: u32) {
    unsafe {
        let p = &mut *std::ptr::addr_of_mut!(PLAYER);
        p.selected_block = (b as u8).max(1);
    }
}

fn collides(px: f32, py: f32, pz: f32) -> bool {
    let r = 0.3;
    let min_x = (px - r).floor() as i32;
    let max_x = (px + r).floor() as i32;
    let min_y = py.floor() as i32;
    let max_y = (py + 1.8).floor() as i32;
    let min_z = (pz - r).floor() as i32;
    let max_z = (pz + r).floor() as i32;
    for x in min_x..=max_x {
        for y in min_y..=max_y {
            for z in min_z..=max_z {
                if get_block(x, y, z) != 0 {
                    return true;
                }
            }
        }
    }
    false
}

fn update_raycast(p: &mut Player) {
    let eye_y = p.y + if p.sneak { 1.35 } else { 1.62 };
    let cp = p.pitch.cos();
    let dx = p.yaw.sin() * cp;
    let dy = p.pitch.sin();
    let dz = p.yaw.cos() * cp;

    let mut prev_x = p.x.floor() as i32;
    let mut prev_y = eye_y.floor() as i32;
    let mut prev_z = p.z.floor() as i32;

    let mut hit = false;
    for step in 1..=28 {
        let t = step as f32 * 0.2;
        let sx = p.x + dx * t;
        let sy = eye_y + dy * t;
        let sz = p.z + dz * t;
        let bx = sx.floor() as i32;
        let by = sy.floor() as i32;
        let bz = sz.floor() as i32;
        if get_block(bx, by, bz) != 0 {
            p.target_x = bx;
            p.target_y = by;
            p.target_z = bz;
            p.target_nx = prev_x - bx;
            p.target_ny = prev_y - by;
            p.target_nz = prev_z - bz;
            hit = true;
            break;
        }
        prev_x = bx;
        prev_y = by;
        prev_z = bz;
    }
    p.has_target = hit;
}

#[no_mangle]
pub extern "C" fn voxel_update(dt: f32) {
    unsafe {
        let p = &mut *std::ptr::addr_of_mut!(PLAYER);
        let dt = dt.clamp(0.0, 0.05);

        let forward_x = p.yaw.sin();
        let forward_z = p.yaw.cos();
        let right_x = p.yaw.cos();
        let right_z = -p.yaw.sin();

        let speed = if p.sneak { 2.2 } else if p.sprint { 6.2 } else { 4.2 };
        let vx = (forward_x * p.mz + right_x * p.mx) * speed;
        let vz = (forward_z * p.mz + right_z * p.mx) * speed;

        let nx = p.x + vx * dt;
        if !collides(nx, p.y, p.z) { p.x = nx; }
        let nz = p.z + vz * dt;
        if !collides(p.x, p.y, nz) { p.z = nz; }

        p.vy -= 18.0 * dt;
        let ny = p.y + p.vy * dt;
        if !collides(p.x, ny, p.z) {
            p.y = ny;
            p.on_ground = false;
        } else {
            if p.vy < 0.0 {
                p.y = ny.floor() + 1.0;
                p.on_ground = true;
            }
            p.vy = 0.0;
        }

        p.x = p.x.clamp(1.0, (WX as f32) - 2.0);
        p.z = p.z.clamp(1.0, (WZ as f32) - 2.0);

        update_raycast(p);

        if p.has_target && p.break_active {
            p.break_timer += dt;
            if p.break_timer >= p.hold_delay {
                set_block(p.target_x, p.target_y, p.target_z, 0);
                p.break_timer = 0.0;
                update_raycast(p);
            }
        } else {
            p.break_timer = 0.0;
        }

        if p.place_req != p.last_place_req {
            p.last_place_req = p.place_req;
            if p.has_target {
                let px = p.target_x + p.target_nx;
                let py = p.target_y + p.target_ny;
                let pz = p.target_z + p.target_nz;
                if get_block(px, py, pz) == 0 {
                    set_block(px, py, pz, p.selected_block);
                    update_raycast(p);
                }
            }
        }
    }
}

#[inline]
fn push_vertex(out: &mut [f32], cursor: &mut usize, max: usize, x: f32, y: f32, z: f32, r: f32, g: f32, b: f32) {
    if *cursor + 6 <= max {
        out[*cursor] = x;
        out[*cursor + 1] = y;
        out[*cursor + 2] = z;
        out[*cursor + 3] = r;
        out[*cursor + 4] = g;
        out[*cursor + 5] = b;
        *cursor += 6;
    }
}

#[inline]
fn push_quad(
    out: &mut [f32], cursor: &mut usize, max: usize,
    p0: [f32; 3], p1: [f32; 3], p2: [f32; 3], p3: [f32; 3],
    r: f32, g: f32, b: f32
) {
    push_vertex(out, cursor, max, p0[0], p0[1], p0[2], r, g, b);
    push_vertex(out, cursor, max, p1[0], p1[1], p1[2], r, g, b);
    push_vertex(out, cursor, max, p2[0], p2[1], p2[2], r, g, b);

    push_vertex(out, cursor, max, p0[0], p0[1], p0[2], r, g, b);
    push_vertex(out, cursor, max, p2[0], p2[1], p2[2], r, g, b);
    push_vertex(out, cursor, max, p3[0], p3[1], p3[2], r, g, b);
}

fn block_color(b: u8, face: u8) -> (f32, f32, f32) {
    let shade = match face {
        0 => 1.0,
        1 => 0.72,
        2 => 0.88,
        3 => 0.88,
        4 => 0.76,
        _ => 0.80,
    };
    let (r, g, bl) = match b {
        1 => if face == 0 { (0.28, 0.72, 0.24) } else { (0.42, 0.58, 0.22) },
        2 => (0.45, 0.30, 0.18),
        3 => (0.50, 0.52, 0.56),
        4 => (0.40, 0.26, 0.14),
        5 => (0.16, 0.48, 0.18),
        6 => (0.82, 0.76, 0.50),
        7 => (0.20, 0.45, 0.80),
        _ => (0.6, 0.6, 0.6),
    };
    (r * shade, g * shade, bl * shade)
}

#[no_mangle]
pub extern "C" fn voxel_build_mesh(out: *mut f32, max_floats: usize) -> usize {
    unsafe {
        if !INITIALIZED {
            generate_world();
            INITIALIZED = true;
        }
        if out.is_null() || max_floats < 6 {
            return 0;
        }
        let slice = std::slice::from_raw_parts_mut(out, max_floats);
        let mut cursor = 0usize;

        for x in 0..WX {
            for y in 0..WY {
                for z in 0..WZ {
                    let b = WORLD[idx(x, y, z)];
                    if b == 0 { continue; }
                    let fx = x as f32;
                    let fy = y as f32;
                    let fz = z as f32;

                    if get_block(x as i32, y as i32 + 1, z as i32) == 0 {
                        let (r,g,bl) = block_color(b, 0);
                        push_quad(&mut slice, &mut cursor, max_floats,
                            [fx, fy+1.0, fz], [fx+1.0, fy+1.0, fz],
                            [fx+1.0, fy+1.0, fz+1.0], [fx, fy+1.0, fz+1.0], r,g,bl);
                    }
                    if get_block(x as i32, y as i32 - 1, z as i32) == 0 {
                        let (r,g,bl) = block_color(b, 1);
                        push_quad(&mut slice, &mut cursor, max_floats,
                            [fx, fy, fz], [fx, fy, fz+1.0],
                            [fx+1.0, fy, fz+1.0], [fx+1.0, fy, fz], r,g,bl);
                    }
                    if get_block(x as i32, y as i32, z as i32 - 1) == 0 {
                        let (r,g,bl) = block_color(b, 2);
                        push_quad(&mut slice, &mut cursor, max_floats,
                            [fx, fy, fz], [fx+1.0, fy, fz],
                            [fx+1.0, fy+1.0, fz], [fx, fy+1.0, fz], r,g,bl);
                    }
                    if get_block(x as i32, y as i32, z as i32 + 1) == 0 {
                        let (r,g,bl) = block_color(b, 3);
                        push_quad(&mut slice, &mut cursor, max_floats,
                            [fx, fy, fz+1.0], [fx, fy+1.0, fz+1.0],
                            [fx+1.0, fy+1.0, fz+1.0], [fx+1.0, fy, fz+1.0], r,g,bl);
                    }
                    if get_block(x as i32 - 1, y as i32, z as i32) == 0 {
                        let (r,g,bl) = block_color(b, 4);
                        push_quad(&mut slice, &mut cursor, max_floats,
                            [fx, fy, fz], [fx, fy+1.0, fz],
                            [fx, fy+1.0, fz+1.0], [fx, fy, fz+1.0], r,g,bl);
                    }
                    if get_block(x as i32 + 1, y as i32, z as i32) == 0 {
                        let (r,g,bl) = block_color(b, 5);
                        push_quad(&mut slice, &mut cursor, max_floats,
                            [fx+1.0, fy, fz], [fx+1.0, fy, fz+1.0],
                            [fx+1.0, fy+1.0, fz+1.0], [fx+1.0, fy+1.0, fz], r,g,bl);
                    }
                }
            }
        }

        // Подсветка выбранного блока (крестик/прицел не нужен в 3D, но выделим блок чуть светлее)
        cursor / 6
    }
}

#[no_mangle]
pub extern "C" fn voxel_get_player(
    x: *mut f32, y: *mut f32, z: *mut f32,
    yaw: *mut f32, pitch: *mut f32,
    sneak: *mut bool, has_target: *mut bool,
    break_progress: *mut f32
) {
    unsafe {
        let p = &*std::ptr::addr_of!(PLAYER);
        if !x.is_null() { *x = p.x; }
        if !y.is_null() { *y = p.y + if p.sneak { 1.35 } else { 1.62 }; }
        if !z.is_null() { *z = p.z; }
        if !yaw.is_null() { *yaw = p.yaw; }
        if !pitch.is_null() { *pitch = p.pitch; }
        if !sneak.is_null() { *sneak = p.sneak; }
        if !has_target.is_null() { *has_target = p.has_target; }
        if !break_progress.is_null() {
            *break_progress = if p.break_active && p.hold_delay > 0.0 {
                (p.break_timer / p.hold_delay).clamp(0.0, 1.0)
            } else { 0.0 };
        }
    }
}

#[no_mangle]
pub extern "C" fn voxel_hello() -> c_int {
    42
}
