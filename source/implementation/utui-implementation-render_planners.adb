--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Restrictions (No_Elaboration_Code);

package body uTUI.Implementation.Render_Planners is

   ----------------
   -- Initialize --
   ----------------

   procedure Initialize
     (Self   : in out Render_Planner;
      Target : uTUI.Rectangles.Rectangle) is
   begin
      Self.Target        := Target;
      Self.Cursor_Column := Target.Left;
      Self.Cursor_Row    := Target.Top;
      Self.Strip_Width   := 0;
      Self.Strip_Height  := 0;
      Self.Done          := uTUI.Rectangles.Is_Empty (Target);
   end Initialize;

   ----------
   -- Next --
   ----------

   function Next
     (Self : in out Render_Planner;
      Area : out uTUI.Rectangles.Rectangle) return Boolean
   is
      Remaining_Rows : Row_Extent;
      Height         : Row_Extent;

   begin
      Area := (others => <>);

      if Self.Done
        or else Self.Buffer.Rows_Capacity = 0
        or else Self.Buffer.Columns_Capacity = 0
      then
         Self.Done := True;

         return False;
      end if;

      Remaining_Rows := Self.Target.Bottom - Self.Cursor_Row;

      --  The width stays fixed throughout a strip. A narrower final strip
      --  may accommodate more rows in the buffer.

      if Self.Cursor_Row = Self.Target.Top then
         Self.Buffer.Query_Extent
           (Desired_Width => Self.Target.Right - Self.Cursor_Column,
            Rows          => Self.Strip_Height,
            Columns       => Self.Strip_Width);

         if Self.Strip_Width = 0 or else Self.Strip_Height = 0 then
            Self.Done := True;

            return False;
         end if;
      end if;

      Height := Row_Extent'Min (Self.Strip_Height, Remaining_Rows);

      Area :=
        (Top    => Self.Cursor_Row,
         Right  => Self.Cursor_Column + Self.Strip_Width,
         Bottom => Self.Cursor_Row + Height,
         Left   => Self.Cursor_Column);

      Self.Buffer.Set_Width (Self.Strip_Width);
      Self.Buffer.Set_Origin
        ((Row    => Self.Cursor_Row,
          Column => Self.Cursor_Column));
      Self.Canvas.Set_Drawing_Area (Area);

      if Area.Bottom < Self.Target.Bottom then
         Self.Cursor_Row := Area.Bottom;
      else
         Self.Cursor_Row    := Self.Target.Top;
         Self.Cursor_Column := Area.Right;
         Self.Done          := Self.Cursor_Column = Self.Target.Right;
      end if;

      return True;
   end Next;

end uTUI.Implementation.Render_Planners;
