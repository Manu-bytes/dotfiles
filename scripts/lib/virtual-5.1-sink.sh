#!/usr/bin/env bash
# Virtual 5.1 surround sink via pw-loopback (causal version, FND-03 + FND-04 + FND-10)
#
# PipeWire loopback that exposes:
#   * a 5.1 sink  (node.name=virtual_sink_51,  media.class=Audio/Sink)
#   * a 5.1 source (node.name=virtual_source_51, media.class=Audio/Source, passive)
# `audio.format=s32` and `stream.dont-remix=true` keep negotiation deterministic so
# PipeWire does not downmix on consumers (e.g. Cava) that request 2ch.
#
# Default sink selection is delegated to the systemd unit
# `pipewire-virtual-sink.service` (After=wireplumber + ExecStartPost=pw-cli poll).
# This script does NOT race the sink with `sleep 1; pactl set-default-sink` (FND-04).
#
# Usage: virtual-5.1-sink.sh

exec pw-loopback -n Virtual5.1 \
    --capture-props='
        media.class=Audio/Sink
        node.description="Virtual_5.1_Sink"
        node.name="virtual_sink_51"
        audio.position=[FL,FR,FC,LFE,RL,RR]
        audio.channels=6
        audio.format=s32
        node.force-quantum=1024' \
    --playback-props='
        node.name="virtual_source_51"
        node.passive=true
        node.autoconnect=false
        node.description="Virtual_Output_Silent"
        audio.position=[FL,FR,FC,LFE,RL,RR]
        audio.channels=6
        audio.format=s32
        stream.dont-remix=true'
