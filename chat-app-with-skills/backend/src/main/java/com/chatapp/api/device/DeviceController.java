package com.chatapp.api.device;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.chatapp.api.device.dto.DeviceDto;
import com.chatapp.api.device.dto.RevokeDeviceRequest;
import com.chatapp.api.device.dto.PushTokenRequest;
import com.chatapp.application.device.DeviceService;
import com.chatapp.application.auth.AuthService;
import com.chatapp.common.api.ApiResponse;
import com.chatapp.common.context.AuthContext;
import com.chatapp.domain.entity.UserDevice;
import com.chatapp.infrastructure.mapper.UserDeviceMapper;
import jakarta.validation.Valid;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/devices")
public class DeviceController {
  private final UserDeviceMapper userDeviceMapper;
  private final AuthService authService;
  private final DeviceService deviceService;

  public DeviceController(UserDeviceMapper userDeviceMapper, AuthService authService, DeviceService deviceService) {
    this.userDeviceMapper = userDeviceMapper;
    this.authService = authService;
    this.deviceService = deviceService;
  }

  @GetMapping
  public ApiResponse<List<DeviceDto>> list() {
    Long userId = AuthContext.requireUserId();
    List<UserDevice> devices = userDeviceMapper.selectList(
        new LambdaQueryWrapper<UserDevice>().eq(UserDevice::getUserId, userId));
    List<DeviceDto> res = new ArrayList<>();
    DateTimeFormatter fmt = DateTimeFormatter.ISO_LOCAL_DATE_TIME;
    for (UserDevice d : devices) {
      String lastSeen = d.getLastSeen() == null ? null : d.getLastSeen().format(fmt);
      res.add(new DeviceDto(d.getDeviceId(), d.getPlatform(), lastSeen));
    }
    return ApiResponse.ok(res);
  }

  @PostMapping("/revoke")
  public ApiResponse<Void> revoke(@Valid @RequestBody RevokeDeviceRequest req) {
    Long userId = AuthContext.requireUserId();
    authService.revokeDevice(userId, req.getDeviceId());
    return ApiResponse.ok(null);
  }

  @PostMapping("/push-token")
  public ApiResponse<Void> pushToken(@Valid @RequestBody PushTokenRequest req) {
    Long userId = AuthContext.requireUserId();
    deviceService.updatePushToken(userId, req.getDeviceId(), req.getPlatform(), req.getPushToken());
    return ApiResponse.ok(null);
  }
}
