package com.chatapp.common.ws;

import java.util.HashMap;
import java.util.Map;

public class WsResponse {
  private String type;
  private String reqId;
  private long ts;
  private Map<String, Object> payload = new HashMap<>();

  public WsResponse() {}

  public WsResponse(String type, String reqId, long ts) {
    this.type = type;
    this.reqId = reqId;
    this.ts = ts;
  }

  public String getType() {
    return type;
  }

  public void setType(String type) {
    this.type = type;
  }

  public String getReqId() {
    return reqId;
  }

  public void setReqId(String reqId) {
    this.reqId = reqId;
  }

  public long getTs() {
    return ts;
  }

  public void setTs(long ts) {
    this.ts = ts;
  }

  public Map<String, Object> getPayload() {
    return payload;
  }

  public void setPayload(Map<String, Object> payload) {
    this.payload = payload;
  }

  public WsResponse put(String key, Object value) {
    this.payload.put(key, value);
    return this;
  }
}
