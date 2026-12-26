--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  uTUI application entry points

with uTUI.Events;
with uTUI.Shells;

package uTUI.Application is

   procedure Initialize;

   procedure Run;

   procedure Finalize;

   procedure Set_Shell (Shell : not null uTUI.Shells.Shell_Access);

   procedure Notify (Sensor : uTUI.Events.Sensor_Identifier);

end uTUI.Application;
