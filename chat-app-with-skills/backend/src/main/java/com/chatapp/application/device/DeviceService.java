package com.chatapp.application.device;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.chatapp.domain.entity.UserDevice;
import com.chatapp.infrastructure.mapper.UserDeviceMapper;
import java.time.LocalDateTime;
import org.springframework.stereotype.Service;

@Service
public class DeviceService {
  private final UserDeviceMapper userDeviceMapper;

  public DeviceService(UserDeviceMapper userDeviceMapper) {
    this.userDeviceMapper = userDeviceMapper;
  }

  public void updatePushToken(Long userId, String deviceId, String platform, String pushToken) {
    UserDevice device = userDeviceMapper.selectOne(
        new LambdaQueryWrapper<UserDevice>()
            .eq(UserDevice::getUserId, userId)
            .eq(UserDevice::getDeviceId, deviceId));
    if (device == null) {
      device = new UserDevice();
      device.setUserId(userId);
      device.setDeviceId(deviceId);
    }
    device.setPlatform(platform);
    device.setPushToken(pushToken);
    device.setLastSeen(LocalDateTime.now());
    if (device.getId() == null) {
      userDeviceMapper.insert(device);
    } else {
      userDeviceMapper.updateById(device);
    }
  }
}
