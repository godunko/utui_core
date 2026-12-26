--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

with Ada.Unchecked_Conversion;

with A0B.Awaits;
with A0B.Callbacks.Generic_Parameterless;
with Atomic.Unsigned_32;

with uTUI.Canvases;
with uTUI.Cell_Buffers;
with uTUI.Implementation.ANSI_Input_Parsers;
with uTUI.Implementation.ANSI_Output_Encoders;
with uTUI.Implementation.Render_Planners;
with uTUI.Rectangles;
with uTUI.Terminal.IO;

package body uTUI.Application is

   Input_Parser : uTUI.Implementation.ANSI_Input_Parsers.ANSI_Input_Parser;
   Frame        : aliased uTUI.Cell_Buffers.Static_Cell_Buffer (256, 256, 256);
   Canvas       : aliased uTUI.Canvases.Canvas (Frame'Access);
   Shell        : uTUI.Shells.Shell_Access;
   Buffer       : aliased uTUI.Code_Unit_Array := [1 .. 4_096 => <>];
   Planner      : uTUI.Implementation.Render_Planners.Render_Planner
                    (Frame'Access, Canvas'Access);
   Sensor       : uTUI.Events.Sensor_Identifier;

   type Wakeup_Reason is
     (Terminal_Input, Terminal_Output, Sensor_Notification, Redraw_Check);

   type Wakeup_Reason_Set is
     array (Wakeup_Reason) of Boolean with Component_Size => 1, Size => 32;

   function To_Reason_Set is
     new Ada.Unchecked_Conversion (Unsigned_32, Wakeup_Reason_Set);

   Await           : aliased A0B.Awaits.Await;
   Wakeup_Reasons  : aliased Atomic.Unsigned_32.Instance :=
     Atomic.Unsigned_32.Init (0);
   Done_Reasons    : Wakeup_Reason_Set := [others => False];
   Wakeup_Callback : constant A0B.Callbacks.Callback :=
     A0B.Awaits.Create_Callback (Await);

   procedure On_Terminal_Input;
   --  Callback for terminal input events. This callback is called from the
   --  context of another task or from the interrupt context.

   procedure On_Terminal_Output;

   package On_Terminal_Output_Callbacks is
     new A0B.Callbacks.Generic_Parameterless (On_Terminal_Output);

   package On_Terminal_Input_Callbacks is
     new A0B.Callbacks.Generic_Parameterless (On_Terminal_Input);

   function Mask (Reason : Wakeup_Reason) return Unsigned_32;

   --------------
   -- Finalize --
   --------------

   procedure Finalize is
   begin
      uTUI.Terminal.IO.Finalize;
   end Finalize;

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize is
   begin
      uTUI.Terminal.IO.Initialize (On_Terminal_Input_Callbacks.Create);
   end Initialize;

   ----------
   -- Mask --
   ----------

   function Mask (Reason : Wakeup_Reason) return Unsigned_32 is
      Value : aliased Unsigned_32 := 0;
      Bits  : Wakeup_Reason_Set with Import, Address => Value'Address;

   begin
      Bits (Reason) := True;

      return Value;
   end Mask;

   ------------
   -- Notify --
   ------------

   procedure Notify (Sensor : uTUI.Events.Sensor_Identifier) is
   begin
      Application.Sensor := Sensor;
      Atomic.Unsigned_32.Op_OR (Wakeup_Reasons, Mask (Sensor_Notification));
      A0B.Callbacks.Emit (Wakeup_Callback);
   end Notify;

   -----------------------
   -- On_Terminal_Input --
   -----------------------

   procedure On_Terminal_Input is
   begin
      Atomic.Unsigned_32.Op_OR (Wakeup_Reasons, Mask (Terminal_Input));
      A0B.Callbacks.Emit (Wakeup_Callback);
   end On_Terminal_Input;

   ------------------------
   -- On_Terminal_Output --
   ------------------------

   procedure On_Terminal_Output is
   begin
      Atomic.Unsigned_32.Op_OR (Wakeup_Reasons, Mask (Terminal_Output));
      A0B.Callbacks.Emit (Wakeup_Callback);
   end On_Terminal_Output;

   ---------
   -- Run --
   ---------

   procedure Run is
      use type uTUI.Events.Event_Kind;

      Request : uTUI.Shells.Request;
      Token   : uTUI.Terminal.Input_Token;
      Event   : uTUI.Events.Event;
      Last    : Natural_32;
      Success : Boolean := True;
      Bounds  : uTUI.Rectangles.Rectangle;
      Area    : uTUI.Rectangles.Rectangle;
      Output_Active    : Boolean := False;
      Rendering_Active : Boolean := False;

   begin
      loop
         if not Output_Active and not Rendering_Active then
            Shell.Need_Request (Request);

            case Request.Kind is
               when uTUI.Shells.None =>
                  null;

               when uTUI.Shells.CUP_DSR_6 =>
                  Last := Buffer'First - 1;
                  uTUI.Implementation.ANSI_Output_Encoders
                    .Encode_CUP_Cursor_Position
                       ((9_998, 9_998), Buffer, Last => Last);
                  uTUI.Implementation.ANSI_Output_Encoders
                    .Encode_DSR_Device_Status_Report
                       (6, Buffer, Last => Last);
                  uTUI.Implementation.ANSI_Input_Parsers
                    .Enable_CPR_Active_Position_Report (Input_Parser);

                  Output_Active := True;
                  uTUI.Terminal.IO.Output
                    (Buffer, Last, On_Terminal_Output_Callbacks.Create);
            end case;
         end if;

         --  Handle terminal input

         if not Done_Reasons (Terminal_Input) then
            Token := uTUI.Terminal.IO.Get;

            if Token.Has_Code or Token.Error or Token.Timeout then
               uTUI.Implementation.ANSI_Input_Parsers.Process
                 (Input_Parser, Token);
               Event :=
                 uTUI.Implementation.ANSI_Input_Parsers.Get_Event
                   (Input_Parser);

               if Event.Kind /= uTUI.Events.None then
                  Shell.Dispatch_Event (Event);
               end if;

            else
               Done_Reasons (Terminal_Input) := True;
            end if;
         end if;

         --  Handle sensor notifications

         if not Done_Reasons (Sensor_Notification) then
            Event := (Kind => uTUI.Events.Sensor, Sensor => Sensor);

            Shell.Dispatch_Event (Event);

            Done_Reasons (Sensor_Notification) := True;
         end if;

         --  Continue a redraw only when the output buffer is available.

         if not Output_Active then
            if not Rendering_Active then
               Shell.Query_Draw (Bounds);
               Done_Reasons (Redraw_Check) := True;

               if not uTUI.Rectangles.Is_Empty (Bounds) then
                  Rendering_Active := True;
                  uTUI.Implementation.Render_Planners.Initialize
                    (Planner, Bounds);
               end if;
            end if;

            if Rendering_Active then
               if uTUI.Implementation.Render_Planners.Next (Planner, Area) then
                  Frame.Clear;
                  Shell.Draw (Canvas);
                  uTUI.Implementation.ANSI_Output_Encoders.Encode
                    (Canvas.Buffer.all, Buffer, Last => Last);

                  Output_Active := True;
                  uTUI.Terminal.IO.Output
                    (Buffer, Last, On_Terminal_Output_Callbacks.Create);

               else
                  Rendering_Active := False;
                  Done_Reasons (Redraw_Check) := False;
               end if;
            end if;
         end if;

         if Done_Reasons (Terminal_Input)
           and then (Output_Active or else not Rendering_Active)
           and then (Output_Active or else Done_Reasons (Redraw_Check))
         then
            A0B.Awaits.Suspend_Until_Callback (Await, Success);

            declare
               Reasons : Unsigned_32;
               Events  : Wakeup_Reason_Set;

            begin
               Atomic.Unsigned_32.Exchange (Wakeup_Reasons, 0, Reasons);
               Events := To_Reason_Set (Reasons);
               Done_Reasons := @ and not Events;

               if Events (Terminal_Output) then
                  Output_Active := False;
               end if;
            end;
         end if;
      end loop;
   end Run;

   ---------------
   -- Set_Shell --
   ---------------

   procedure Set_Shell (Shell : not null uTUI.Shells.Shell_Access) is
   begin
      Application.Shell := Shell;
   end Set_Shell;

end uTUI.Application;
