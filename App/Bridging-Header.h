#ifndef Bridging_Header_h
#define Bridging_Header_h

#include <stdbool.h>
#include <stdint.h>

void voxel_init(void);
void voxel_reset_world(void);
void voxel_set_input(
    float mx, float mz,
    float look_dx, float look_dy,
    bool jump, bool sneak, bool sprint
);
void voxel_set_actions(bool break_active, bool place_once, uint32_t hold_delay_ms);
void voxel_select_block(uint32_t b);
void voxel_update(float dt);
size_t voxel_build_mesh(float *out, size_t max_floats);
void voxel_get_player(
    float *x, float *y, float *z,
    float *yaw, float *pitch,
    bool *sneak, bool *has_target,
    float *break_progress
);
int voxel_hello(void);

#endif
