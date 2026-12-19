#!/bin/bash
# Script: coolmanager.sh
# chmod -v +x coolmanager.sh
# ./coolmanager.sh
#
# Включает вентилятор на GPIO $pin при $onTemp °C и выше, выключает при
# $offTemp °C и ниже. При каждом переключении пишет строку в stdout (под
# systemd она попадает в журнал coolmanager.service) и время переключения
# (unix-время) в $stateDir/fan_last_on или $stateDir/fan_last_off.
# Каталог задаётся переменной COOLMANAGER_STATE_DIR (по умолчанию
# /var/lib/coolmanager). Ошибка записи не мешает управлять вентилятором.
#   -p  печатать температуру и состояние пина на каждом шаге
#   -l  дублировать переключения в syslog (logger -t coolmanager)
if [ "$1" == "-p" ]; then
   echo "$(date) @ $(hostname)"
   echo "-------------------------------------------"
fi
onTemp=58
offTemp=46
pin=15
sleepTime=5
tag="coolmanager"
# Каталог состояния (на Pi с SD-картой лучше указать внешний диск)
stateDir=${COOLMANAGER_STATE_DIR:-/var/lib/coolmanager}
mkdir -p "$stateDir" 2>/dev/null

# Переключение пина: сообщение и время пишутся, только если состояние
# действительно изменилось
switchFan() {
   local state=$1 level=$2 temp=$3 tmp current want
   tmp=$(pinctrl get $pin)
   current=${tmp:15:2}
   pinctrl set $pin op $level
   if [ "$state" == "on" ]; then want=hi; else want=lo; fi
   if [ "$current" != "$want" ]; then
      echo "Fan $state => ${temp}'C"
      date +%s > "$stateDir/fan_last_$state" 2>/dev/null
      if [ "$logSyslog" == "1" ]; then
         logger -t $tag "Fan $state => ${temp}'C"
      fi
   fi
}

logSyslog=0
[ "$1" == "-l" ] && logSyslog=1

while true
do
   cpuTemp=$(</sys/class/thermal/thermal_zone0/temp)
   temp=$((cpuTemp/1000))
   if [ $temp -ge $onTemp ]; then
      switchFan on dh $temp
   fi
   if [ $temp -le $offTemp ]; then
      switchFan off dl $temp
   fi
   if [ "$1" == "-p" ]; then
      tmp=$(pinctrl get $pin)
      echo "CPU => ${temp}'C, pin status ${tmp:15:2}"
   fi
   sleep $sleepTime
done
